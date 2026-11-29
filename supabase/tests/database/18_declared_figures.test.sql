begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(16);

-- ---------------------------------------------------------------------------
-- The figures a site declares, stored beside the figures the database
-- computes. The owner asked for both to exist side by side: the site keeps
-- its own arithmetic, the system keeps the owner's, and the review page shows
-- the gap between them.
--
-- public.certificates gains declared_tests_total and public.site_collections
-- gains declared_collected_total. Both are nullable, both refuse a negative
-- value, and no total reads either of them.
--
-- Site A carries the totals fixture and receives no row during the test, so
-- the last three assertions pin the computed figures with absurd declared
-- values written over them. Site B is where the writes are exercised.
-- ---------------------------------------------------------------------------
create schema t18;

create function t18.id(name text) returns uuid
language sql stable as $$ select current_setting('t18.' || name)::uuid $$;

grant usage on schema t18 to authenticated;
grant execute on all functions in schema t18 to authenticated;

select set_config('t18.admin', tests.create_user('t18-admin@example.test', 'admin')::text, true);
select set_config('t18.s_a', tests.create_user('t18-site-a@example.test', 'site_user')::text, true);
select set_config('t18.s_b', tests.create_user('t18-site-b@example.test', 'site_user')::text, true);

select set_config('t18.a', gen_random_uuid()::text, true);
select set_config('t18.b', gen_random_uuid()::text, true);
select set_config('t18.cert_a', gen_random_uuid()::text, true);
select set_config('t18.coll_a', gen_random_uuid()::text, true);

-- A site user may not write the id column: the grant covers the business
-- columns only, so site B's certificate is found by its site and its date.
create function t18.cert_b() returns uuid language sql stable as $$
  select id from public.certificates
  where site_id = t18.id('b') and certificate_date = '2099-02-10'
$$;

insert into public.sites (id, code, name, is_active) values
  (t18.id('a'), 'T18-SITE-A', 'T18 Site A', true),
  (t18.id('b'), 'T18-SITE-B', 'T18 Site B', true);

insert into public.user_sites (user_id, site_id) values
  (t18.id('s_a'), t18.id('a')),
  (t18.id('s_b'), t18.id('b'));

-- Site A: works 1000.00, settled 400.00 + 100.00, so the closed portion is
-- 500.00. One approved certificate of 300.00 after the cutoff makes
-- tests_total 800.00; one receipt of 200.00 makes collected_total 700.00.
insert into public.site_opening_balances
  (site_id, cutoff_date, works_to_cutoff, settled_first, settled_second, created_by) values
  (t18.id('a'), '2098-12-31', 1000.00, 400.00, 100.00, t18.id('admin'));

insert into public.certificates
  (id, site_id, certificate_date, amount, status, created_by) values
  (t18.id('cert_a'), t18.id('a'), '2099-01-10', 300.00, 'approved', t18.id('admin'));

insert into public.site_collections
  (id, site_id, bucket, amount, collected_on, reference, created_by) values
  (t18.id('coll_a'), t18.id('a'), 'finance_authority', 200.00, '2099-01-20', 'R18-A1', t18.id('admin'));

-- 1-4: both columns exist, carry the money type the project uses, and may be
-- left empty.
select col_type_is('public', 'certificates', 'declared_tests_total', 'numeric(18,2)',
  'certificates.declared_tests_total is numeric(18,2)');
select col_is_null('public', 'certificates', 'declared_tests_total',
  'certificates.declared_tests_total is nullable: a site need not declare one');
select col_type_is('public', 'site_collections', 'declared_collected_total', 'numeric(18,2)',
  'site_collections.declared_collected_total is numeric(18,2)');
select col_is_null('public', 'site_collections', 'declared_collected_total',
  'site_collections.declared_collected_total is nullable: a site need not declare one');

-- 5-10: the site user of site B may write and then correct its own declared
-- figure through the column-scoped grants.
select tests.act_as(t18.id('s_b'));

select lives_ok(
  format($$insert into public.certificates (site_id, certificate_date, amount, declared_tests_total)
           values (%L, '2099-02-10', 50.00, 1234.50)$$, t18.id('b')),
  'a site user may declare a cumulative tests figure on its own draft'
);

select is(
  (select declared_tests_total::text from public.certificates where id = t18.cert_b()),
  '1234.50',
  'the declared figure is stored exactly as entered'
);

select throws_ok(
  format($$insert into public.certificates (site_id, certificate_date, amount, declared_tests_total)
           values (%L, '2099-03-10', 10.00, -1)$$, t18.id('b')),
  '23514', null, 'a negative declared tests figure is rejected'
);

select lives_ok(
  format($$insert into public.certificates (site_id, certificate_date, amount)
           values (%L, '2099-04-10', 10.00)$$, t18.id('b')),
  'a certificate with no declared figure at all is accepted'
);

select lives_ok(
  format($$update public.certificates set declared_tests_total = 2000.00 where id = %L$$,
    t18.cert_b()),
  'a site user may correct the declared figure while the certificate is a draft'
);

select is(
  (select declared_tests_total::text from public.certificates where id = t18.cert_b()),
  '2000.00',
  'the corrected declared figure is the one that is stored'
);

select tests.reset_role();

-- 11-13: the collection side. The site user has no insert path into
-- site_collections yet, so the admin exercises the column.
select tests.act_as(t18.id('admin'));

select lives_ok(
  format($$insert into public.site_collections
             (site_id, bucket, amount, collected_on, declared_collected_total)
           values (%L, 'finance_authority', 25.00, '2099-02-20', 4321.00)$$, t18.id('b')),
  'a declared cumulative collected figure may be recorded with a receipt'
);

select throws_ok(
  format($$insert into public.site_collections
             (site_id, bucket, amount, collected_on, declared_collected_total)
           values (%L, 'finance_authority', 25.00, '2099-03-20', -1)$$, t18.id('b')),
  '23514', null, 'a negative declared collected figure is rejected'
);

select lives_ok(
  format($$insert into public.site_collections (site_id, bucket, amount, collected_on)
           values (%L, 'finance_authority', 25.00, '2099-04-20')$$, t18.id('b')),
  'a receipt with no declared figure at all is accepted'
);

select tests.reset_role();

-- Absurd declared figures written over site A's existing rows. Nothing else
-- about site A changes, so the three reporting functions must still report
-- the computed figures and ignore these entirely.
update public.certificates set declared_tests_total = 999999.00 where id = t18.id('cert_a');
update public.site_collections set declared_collected_total = 888888.00 where id = t18.id('coll_a');

-- 14-16: the totals do not move.
select tests.act_as(t18.id('s_a'));

select results_eq(
  format($$select tests_total, collected_total, remaining, tests_total_inclusive, remaining_inclusive
           from public.site_cumulative_totals(%L)$$, t18.id('a')),
  $$values ('800.00'::text, '700.00'::text, '100.00'::text, '800.00'::text, '100.00'::text)$$,
  'site_cumulative_totals ignores the declared figures'
);

select results_eq(
  $$select site_count, tests_total, collected_total, remaining from public.quality_grand_total()$$,
  $$values (1::bigint, '800.00'::text, '700.00'::text, '100.00'::text)$$,
  'quality_grand_total ignores the declared figures'
);

select results_eq(
  format($$select receipt_count, bucket_total from public.site_collection_summary(%L)
           where bucket = 'finance_authority'$$, t18.id('a')),
  $$values (1::bigint, '200.00'::text)$$,
  'site_collection_summary ignores the declared figures'
);

select tests.reset_role();

select finish();
rollback;
