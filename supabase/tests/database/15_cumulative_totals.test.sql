begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(20);

-- ---------------------------------------------------------------------------
-- The three cumulative figures, against fixtures computed by hand from the
-- source workbook's own formulas:
--   إجمالي الاختبارات = (D + E) + approved certificates after the cutoff
--   إجمالي المحصل     = (D + E) + counting-bucket receipts after the cutoff
--   المتبقي           = the difference, signed (ruling R2)
-- The cutoff is exclusive (R5): a certificate or receipt dated exactly on it
-- is already inside D and E, and counting it again would double it.
--
-- The functions are SECURITY INVOKER, so the only honest way to check what a
-- site user sees is to call them as that user. The grand total cannot be
-- filtered by a fixture prefix, so it is asserted as a user mapped to the
-- fixture sites alone; the DEV project carries real sites of its own.
-- ---------------------------------------------------------------------------
create schema t15;

create function t15.id(name text) returns uuid
language sql stable as $$ select current_setting('t15.' || name)::uuid $$;

grant usage on schema t15 to authenticated;
grant execute on all functions in schema t15 to authenticated;

select set_config('t15.admin', tests.create_user('t15-admin@example.test', 'admin')::text, true);
select set_config('t15.s_all', tests.create_user('t15-all@example.test', 'site_user')::text, true);
select set_config('t15.s_b', tests.create_user('t15-b@example.test', 'site_user')::text, true);

select set_config('t15.a', gen_random_uuid()::text, true);
select set_config('t15.b', gen_random_uuid()::text, true);
select set_config('t15.c', gen_random_uuid()::text, true);
select set_config('t15.d', gen_random_uuid()::text, true);

-- Site C is archived: it must not appear at all.
insert into public.sites (id, code, name, is_active) values
  (t15.id('a'), 'T15-SITE-A', 'T15 Site A', true),
  (t15.id('b'), 'T15-SITE-B', 'T15 Site B', true),
  (t15.id('c'), 'T15-SITE-C', 'T15 Site C', false),
  (t15.id('d'), 'T15-SITE-D', 'T15 Site D', true);

insert into public.user_sites (user_id, site_id) values
  (t15.id('s_all'), t15.id('a')),
  (t15.id('s_all'), t15.id('b')),
  (t15.id('s_all'), t15.id('c')),
  (t15.id('s_all'), t15.id('d')),
  (t15.id('s_b'), t15.id('b'));

-- Site A: C = 1000.00, D = 400.00, E = 100.00, so F = 500.00 and the
-- historically closed portion (D + E) is 500.00.
-- Site D: C = 600.00, D = 200.00, E = 100.00, nothing since the cutoff.
-- Site B: no opening row at all, so no cutoff and no history.
insert into public.site_opening_balances
  (site_id, cutoff_date, works_to_cutoff, settled_first, settled_second, created_by) values
  (t15.id('a'), '2098-12-31', 1000.00, 400.00, 100.00, t15.id('admin')),
  (t15.id('d'), '2098-12-31',  600.00, 200.00, 100.00, t15.id('admin'));

-- Site A since the cutoff: 300 + 200 approved = 500.00 counted; 50.00 in
-- review is pending, not counted; a draft, a soft-deleted approved row and an
-- approved certificate dated exactly on the cutoff count toward nothing.
insert into public.certificates
  (site_id, certificate_date, amount, status, created_by, deleted_at, deleted_by) values
  (t15.id('a'), '2099-01-10', 300.00, 'approved',  t15.id('admin'), null,  null),
  (t15.id('a'), '2099-02-10', 200.00, 'approved',  t15.id('admin'), null,  null),
  (t15.id('a'), '2099-03-10',  50.00, 'in_review', t15.id('admin'), null,  null),
  (t15.id('a'), '2099-04-10',   7.00, 'draft',     t15.id('admin'), null,  null),
  (t15.id('a'), '2099-05-10', 999.00, 'approved',  t15.id('admin'), now(), t15.id('admin')),
  (t15.id('a'), '2098-12-31', 888.00, 'approved',  t15.id('admin'), null,  null),
  (t15.id('b'), '2097-01-15',  10.00, 'approved',  t15.id('admin'), null,  null);

-- Site A's receipts: 250 + 100 + 50 - 20 = 380.00 collected. فائض عام is not
-- collected (R1); a soft-deleted receipt and one dated on the cutoff are not
-- collected either. A returned receipt is the negative row.
select set_config('t15.r_doomed', gen_random_uuid()::text, true);

insert into public.site_collections
  (id, site_id, bucket, amount, collected_on, reference, created_by, deleted_at, deleted_by) values
  (gen_random_uuid(), t15.id('a'), 'finance_authority',  250.00, '2099-01-20', 'R-A1', t15.id('admin'), null,  null),
  (gen_random_uuid(), t15.id('a'), 'under_review',       100.00, '2099-02-20', 'R-A2', t15.id('admin'), null,  null),
  (gen_random_uuid(), t15.id('a'), 'supply_deposit',      50.00, '2099-03-20', 'R-A3', t15.id('admin'), null,  null),
  (gen_random_uuid(), t15.id('a'), 'finance_authority',  -20.00, '2099-04-20', 'R-A4', t15.id('admin'), null,  null),
  (gen_random_uuid(), t15.id('a'), 'surplus',           1000.00, '2099-05-20', 'R-A5', t15.id('admin'), null,  null),
  (t15.id('r_doomed'), t15.id('a'), 'finance_authority', 777.00, '2099-06-20', 'R-A6', t15.id('admin'), now(), t15.id('admin')),
  (gen_random_uuid(), t15.id('a'), 'finance_authority',  666.00, '2098-12-31', 'R-A7', t15.id('admin'), null,  null),
  (gen_random_uuid(), t15.id('b'), 'finance_authority',   40.00, '2097-02-20', 'R-B1', t15.id('admin'), null,  null);

-- 1-3: the functions exist.
select has_function('public'::name, 'site_cumulative_totals'::name,
  'the per-site cumulative totals function exists');
select has_function('public'::name, 'quality_grand_total'::name,
  'the grand total function exists');
select has_function('public'::name, 'site_collection_summary'::name,
  'the per-bucket collection breakdown exists');

-- 4-14: the admin's per-site view, filtered to the fixture sites.
select tests.act_as(t15.id('admin'));

select results_eq(
  $$select site_code from public.site_cumulative_totals() where site_code like 'T15-%'$$,
  $$values ('T15-SITE-A'::text), ('T15-SITE-B'), ('T15-SITE-D')$$,
  'one row per non-archived site, ordered by code; the archived site is absent'
);

select results_eq(
  $$select opening_settled, opening_unsettled from public.site_cumulative_totals()
    where site_code = 'T15-SITE-A'$$,
  $$values ('500.00'::text, '500.00'::text)$$,
  'the historically closed portion is D + E, and F is reported beside it'
);

select results_eq(
  $$select tests_since_cutoff, tests_pending from public.site_cumulative_totals()
    where site_code = 'T15-SITE-A'$$,
  $$values ('500.00'::text, '50.00'::text)$$,
  'only approved certificates after the cutoff count; the draft, the soft-deleted row and the one dated on the cutoff count toward nothing'
);

select results_eq(
  $$select collected_since_cutoff from public.site_cumulative_totals()
    where site_code = 'T15-SITE-A'$$,
  $$values ('380.00'::text)$$,
  'a returned receipt reduces the collected total, and فائض عام, the soft-deleted receipt and the one dated on the cutoff are excluded'
);

select results_eq(
  $$select tests_total, collected_total, remaining from public.site_cumulative_totals()
    where site_code = 'T15-SITE-A'$$,
  $$values ('1000.00'::text, '880.00'::text, '120.00'::text)$$,
  'the three cumulative figures match the workbook''s CF, CG and CF - CG'
);

select results_eq(
  $$select opening_settled, tests_total, collected_total, remaining
    from public.site_cumulative_totals() where site_code = 'T15-SITE-B'$$,
  $$values ('0'::text, '10.00'::text, '40.00'::text, '-30.00'::text)$$,
  'a site with no opening balance row counts everything it has, and an overpaid site keeps its negative remainder'
);

select results_eq(
  $$select opening_settled, tests_total, collected_total, remaining
    from public.site_cumulative_totals() where site_code = 'T15-SITE-D'$$,
  $$values ('300.00'::text, '300.00'::text, '300.00'::text, '0.00'::text)$$,
  'a site with an opening balance and nothing since returns its opening figures, not zeros'
);

select results_eq(
  $$select site_code from public.site_cumulative_totals(
      (select id from public.sites where code = 'T15-SITE-B'))$$,
  $$values ('T15-SITE-B'::text)$$,
  'p_site_id narrows the result to that site alone'
);

select set_eq(
  format($$select bucket, receipt_count, bucket_total
           from public.site_collection_summary(%L)$$, t15.id('a')),
  $$values ('finance_authority'::text, 2::bigint, '230.00'::text),
          ('under_review',             1::bigint, '100.00'),
          ('supply_deposit',           1::bigint, '50.00'),
          ('correction',               0::bigint, '0'),
          ('rejected_receipt',         0::bigint, '0'),
          ('surplus',                  1::bigint, '1000.00')$$,
  'the breakdown lists every bucket, including the empty ones, over the same post-cutoff window'
);

select results_eq(
  format($$select label_ar, counts_as_collected
           from public.site_collection_summary(%L) where bucket = 'surplus'$$, t15.id('a')),
  $$values ('فائض عام'::text, false)$$,
  'فائض عام is listed with its own label and marked as not collected'
);

select is(
  (
    select sum(bucket_total::numeric)::text
    from public.site_collection_summary(t15.id('a'))
    where counts_as_collected
  ),
  '380.00',
  'the counting buckets add up to the site''s collected figure, so a difference can be chased to a bucket'
);

select tests.reset_role();

-- 15-16: a user mapped to the fixture sites alone, so the grand total is exact.
select tests.act_as(t15.id('s_all'));

select results_eq(
  $$select site_count, tests_total, collected_total, remaining, tests_pending
    from public.quality_grand_total()$$,
  $$values (3::bigint, '1310.00'::text, '1220.00'::text, '90.00'::text, '50.00'::text)$$,
  'the grand total is the database''s own sum over exactly the rows the caller can see'
);

select results_eq(
  $$select site_code from public.site_cumulative_totals()$$,
  $$values ('T15-SITE-A'::text), ('T15-SITE-B'), ('T15-SITE-D')$$,
  'an archived site stays absent even for a user mapped to it'
);

select tests.reset_role();

-- 17-18: a site user reaching one site only, with no site filter passed.
select tests.act_as(t15.id('s_b'));

select results_eq(
  $$select site_code, tests_total, collected_total, remaining
    from public.site_cumulative_totals()$$,
  $$values ('T15-SITE-B'::text, '10.00'::text, '40.00'::text, '-30.00'::text)$$,
  'a site user sees their own site only, with no site filter passed'
);

select results_eq(
  $$select site_count, tests_total, collected_total, remaining, tests_pending
    from public.quality_grand_total()$$,
  $$values (1::bigint, '10.00'::text, '40.00'::text, '-30.00'::text, '0'::text)$$,
  'the grand total of a site user equals the sum of the rows that user can see'
);

select tests.reset_role();

-- 19-20: the shape the convention requires.
select is(
  (
    select count(*)
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname in ('site_cumulative_totals', 'quality_grand_total', 'site_collection_summary')
      and p.prosecdef = false
      and has_function_privilege('authenticated', p.oid, 'execute')
      and not has_function_privilege('anon', p.oid, 'execute')
  ),
  3::bigint,
  'all three aggregates are security invoker and reachable only by an authenticated caller'
);

select has_index('public'::name, 'certificates'::name, 'certificates_site_date_idx'::name,
  'the per-site certificate scan has an index');

select finish();
rollback;
