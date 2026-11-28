begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(6);

-- ---------------------------------------------------------------------------
-- Two cumulative tests totals, one inclusive of the certificates still under
-- review and one without them. The owner asked for both:
--   "يظهرلى الاتنين، يظهرهالى مره شامله المراجعه ومره غير شامله المراجعه"
-- and for the remainder to stay a plain signed subtraction:
--   "انا عايز يجبلى المتبقى اللى هو اجمالى الاختبارات ناقص المحصل".
--
-- So site_cumulative_totals and quality_grand_total each gain two columns:
--   tests_total_inclusive = opening + approved + pending
--   remaining_inclusive   = tests_total_inclusive - collected_total
-- The existing tests_total and remaining keep counting approved work only.
--
-- The functions are SECURITY INVOKER, so they are called as a real user. The
-- grand total is asserted as a user mapped to the fixture sites alone, since
-- the DEV project carries real sites of its own.
-- ---------------------------------------------------------------------------
create schema t17;

create function t17.id(name text) returns uuid
language sql stable as $$ select current_setting('t17.' || name)::uuid $$;

grant usage on schema t17 to authenticated;
grant execute on all functions in schema t17 to authenticated;

select set_config('t17.admin', tests.create_user('t17-admin@example.test', 'admin')::text, true);
select set_config('t17.s_all', tests.create_user('t17-all@example.test', 'site_user')::text, true);

select set_config('t17.a', gen_random_uuid()::text, true);
select set_config('t17.b', gen_random_uuid()::text, true);

insert into public.sites (id, code, name, is_active) values
  (t17.id('a'), 'T17-SITE-A', 'T17 Site A', true),
  (t17.id('b'), 'T17-SITE-B', 'T17 Site B', true);

insert into public.user_sites (user_id, site_id) values
  (t17.id('s_all'), t17.id('a')),
  (t17.id('s_all'), t17.id('b'));

-- Site A: C = 1000.00, D = 400.00, E = 100.00, so the closed portion (D + E)
-- is 500.00. Site B has no opening row at all.
insert into public.site_opening_balances
  (site_id, cutoff_date, works_to_cutoff, settled_first, settled_second, created_by) values
  (t17.id('a'), '2098-12-31', 1000.00, 400.00, 100.00, t17.id('admin'));

-- Site A after the cutoff: 300 + 200 approved = 500.00 counted, 50.00 still in
-- review. Site B: 10.00 approved and nothing pending.
insert into public.certificates
  (site_id, certificate_date, amount, status, created_by) values
  (t17.id('a'), '2099-01-10', 300.00, 'approved',  t17.id('admin')),
  (t17.id('a'), '2099-02-10', 200.00, 'approved',  t17.id('admin')),
  (t17.id('a'), '2099-03-10',  50.00, 'in_review', t17.id('admin')),
  (t17.id('b'), '2097-01-15',  10.00, 'approved',  t17.id('admin'));

-- Site A collects 200.00 after the cutoff. Site B collects 100.00 against
-- 10.00 of work, so it is overpaid and its remainder stays negative.
insert into public.site_collections
  (id, site_id, bucket, amount, collected_on, reference, created_by) values
  (gen_random_uuid(), t17.id('a'), 'finance_authority', 200.00, '2099-01-20', 'R17-A1', t17.id('admin')),
  (gen_random_uuid(), t17.id('b'), 'finance_authority', 100.00, '2097-02-20', 'R17-B1', t17.id('admin'));

select tests.act_as(t17.id('admin'));

-- 1-2: site A, which has a certificate under review.
select results_eq(
  $$select tests_total, tests_pending, tests_total_inclusive
    from public.site_cumulative_totals() where site_code = 'T17-SITE-A'$$,
  $$values ('1000.00'::text, '50.00'::text, '1050.00'::text)$$,
  'the inclusive tests total adds the amount under review, and the approved-only total is unchanged by it'
);

select results_eq(
  $$select collected_total, remaining, remaining_inclusive
    from public.site_cumulative_totals() where site_code = 'T17-SITE-A'$$,
  $$values ('700.00'::text, '300.00'::text, '350.00'::text)$$,
  'the inclusive remainder is the inclusive tests total minus the same collected figure'
);

-- 3: the two inclusive figures differ from the official ones by exactly the
-- pending amount, so a reader can always chase the gap to one number.
select is(
  (
    select ((tests_total_inclusive::numeric - tests_total::numeric)
            - (remaining_inclusive::numeric - remaining::numeric))::text
    from public.site_cumulative_totals() where site_code = 'T17-SITE-A'
  ),
  '0.00',
  'the inclusive total and the inclusive remainder are both raised by the same pending amount'
);

-- 4: a site with nothing under review, and overpaid, so the signed remainder
-- is negative in both columns with no clamping.
select results_eq(
  $$select tests_total, tests_pending, tests_total_inclusive, remaining, remaining_inclusive
    from public.site_cumulative_totals() where site_code = 'T17-SITE-B'$$,
  $$values ('10.00'::text, '0'::text, '10.00'::text, '-90.00'::text, '-90.00'::text)$$,
  'with no certificate under review the inclusive figures equal the official ones, and an overpaid site keeps both remainders negative'
);

select tests.reset_role();

-- 5: the grand total, as a user mapped to the fixture sites alone.
select tests.act_as(t17.id('s_all'));

select results_eq(
  $$select site_count, tests_total, tests_total_inclusive, remaining, remaining_inclusive, tests_pending
    from public.quality_grand_total()$$,
  $$values (2::bigint, '1010.00'::text, '1060.00'::text, '210.00'::text, '260.00'::text, '50.00'::text)$$,
  'the grand total sums both tests totals and both remainders over exactly the sites the caller can see'
);

select tests.reset_role();

-- 6: recreating the two functions must not lose their grants.
select is(
  (
    select count(*)
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname in ('site_cumulative_totals', 'quality_grand_total')
      and p.prosecdef = false
      and has_function_privilege('authenticated', p.oid, 'execute')
      and not has_function_privilege('anon', p.oid, 'execute')
  ),
  2::bigint,
  'both aggregates stay security invoker and reachable only by an authenticated caller'
);

select finish();
rollback;
