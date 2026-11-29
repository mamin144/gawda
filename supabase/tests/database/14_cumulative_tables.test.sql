begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(20);

-- The cumulative layer stores three things: the bucket reference data that
-- decides what counts as collected, the individual collection receipts, and
-- the per-site historical opening balance that the cumulative figures start
-- from. The rules this file pins come from the source workbook, not from
-- taste: see docs/superpowers/specs/2026-11-25-cumulative-financial-layer-design.md
-- rulings R1 (surplus is not collected), R3 (the counting rule is data) and
-- R5 (history is cut off by date, per site).

create schema t14;

create function t14.id(name text) returns uuid
language sql stable as $$ select current_setting('t14.' || name)::uuid $$;

grant usage on schema t14 to authenticated;
grant execute on all functions in schema t14 to authenticated;

select set_config('t14.admin', tests.create_user('t14-admin@example.test', 'admin')::text, true);
select set_config('t14.s1', tests.create_user('t14-s1@example.test', 'site_user')::text, true);

select set_config('t14.site1', gen_random_uuid()::text, true);
select set_config('t14.site2', gen_random_uuid()::text, true);

insert into public.sites (id, code, name, is_active) values
  (t14.id('site1'), 'T14-SITE-1', 'T14 Site 1', true),
  (t14.id('site2'), 'T14-SITE-2', 'T14 Site 2', true);

-- The site user reaches site1 only.
insert into public.user_sites (user_id, site_id) values
  (t14.id('s1'), t14.id('site1'));

-- ---------------------------------------------------------------------------
-- 1-4: the tables exist and every one of them is protected by RLS.
-- ---------------------------------------------------------------------------

select has_table('public', 'collection_buckets', 'the bucket reference table exists');
select has_table('public', 'site_collections', 'the collection receipts table exists');
select has_table('public', 'site_opening_balances', 'the per-site opening balance table exists');

select is(
  (
    select count(*)
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relname in ('collection_buckets', 'site_collections', 'site_opening_balances')
      and c.relrowsecurity
  ),
  3::bigint,
  'all three cumulative tables have row level security enabled'
);

-- ---------------------------------------------------------------------------
-- 5: the bucket rule is data. Exactly the three buckets the workbook adds
-- into إجمالي المحصل count; فائض عام (surplus) does not (R1).
-- ---------------------------------------------------------------------------

select set_eq(
  $$select code, counts_as_collected from public.collection_buckets$$,
  $$values ('finance_authority'::text, true), ('under_review', true),
           ('supply_deposit', true), ('correction', false),
           ('rejected_receipt', false), ('surplus', false)$$,
  'the six buckets are seeded and only the workbook''s three collected buckets count'
);

-- ---------------------------------------------------------------------------
-- 6-10: the constraints that stop impossible money from being stored.
-- ---------------------------------------------------------------------------

select throws_ok(
  format(
    $$insert into public.site_collections (site_id, bucket, amount, collected_on, created_by)
      values (%L, 'finance_authority', 0, '2026-01-10', %L)$$,
    t14.id('site1'), t14.id('admin')
  ),
  '23514',
  null,
  'a receipt of zero is rejected: it records nothing'
);

select lives_ok(
  format(
    $$insert into public.site_collections (site_id, bucket, amount, collected_on, created_by)
      values (%L, 'finance_authority', -20.00, '2026-01-11', %L)$$,
    t14.id('site1'), t14.id('admin')
  ),
  'a returned receipt is stored as a negative amount'
);

select throws_ok(
  format(
    $$insert into public.site_collections (site_id, bucket, amount, collected_on, created_by)
      values (%L, 'no_such_bucket', 10.00, '2026-01-12', %L)$$,
    t14.id('site1'), t14.id('admin')
  ),
  '23503',
  null,
  'a receipt in an unknown bucket is rejected'
);

select throws_ok(
  format(
    $$insert into public.site_opening_balances
        (site_id, cutoff_date, works_to_cutoff, settled_first, settled_second, created_by)
      values (%L, '2025-12-31', 1000.00, 700.00, 400.00, %L)$$,
    t14.id('site2'), t14.id('admin')
  ),
  '23514',
  null,
  'settled more than worked is rejected, so the old remainder can never be negative'
);

insert into public.site_opening_balances
  (site_id, cutoff_date, works_to_cutoff, settled_first, settled_second, created_by)
values (t14.id('site1'), '2025-12-31', 1000.00, 400.00, 100.00, t14.id('admin'));

select throws_ok(
  format(
    $$insert into public.site_opening_balances
        (site_id, cutoff_date, works_to_cutoff, created_by)
      values (%L, '2024-06-30', 50.00, %L)$$,
    t14.id('site1'), t14.id('admin')
  ),
  '23505',
  null,
  'a site carries one opening balance, not a history of them'
);

-- ---------------------------------------------------------------------------
-- 11-17: who may read and write a receipt. Site isolation lives in RLS, so
-- the only proof is a call made as a site user with no filter passed.
-- ---------------------------------------------------------------------------

select set_config('t14.r_own', gen_random_uuid()::text, true);
select set_config('t14.r_other', gen_random_uuid()::text, true);
select set_config('t14.r_doomed', gen_random_uuid()::text, true);

insert into public.site_collections
  (id, site_id, bucket, amount, collected_on, reference, created_by)
values
  (t14.id('r_own'),    t14.id('site1'), 'finance_authority', 250.00, '2026-02-01', 'R-1', t14.id('admin')),
  (t14.id('r_other'),  t14.id('site2'), 'finance_authority', 999.00, '2026-02-02', 'R-2', t14.id('admin')),
  (t14.id('r_doomed'), t14.id('site1'), 'supply_deposit',     50.00, '2026-02-03', 'R-3', t14.id('admin'));

select tests.act_as(t14.id('s1'));

select set_eq(
  $$select reference from public.site_collections where reference like 'R-%'$$,
  $$values ('R-1'::text), ('R-3')$$,
  'a site user sees their own site''s receipts only, with no site filter passed'
);

select throws_ok(
  format(
    $$insert into public.site_collections (site_id, bucket, amount, collected_on)
      values (%L, 'surplus', 10.00, '2026-02-04')$$,
    t14.id('site1')
  ),
  '42501',
  null,
  'a site user cannot record a surplus receipt: the other buckets stay the admin''s'
);

select throws_ok(
  format(
    $$insert into public.site_opening_balances (site_id, cutoff_date, works_to_cutoff)
      values (%L, '2025-12-31', 10.00)$$,
    t14.id('site2')
  ),
  '42501',
  null,
  'a site user cannot write an opening balance'
);

select tests.reset_role();
select tests.act_as(t14.id('admin'));

select is(
  (select (public.delete_site_collection(t14.id('r_doomed'), 'entered twice')).deleted_at is not null),
  true,
  'the admin soft-deletes a receipt through the RPC'
);

select is(
  (
    select count(*) from public.audit_logs
    where entity = 'site_collection'
      and entity_id = t14.id('r_doomed')
      and action = 'delete_site_collection'
  ),
  1::bigint,
  'deleting a receipt is audited'
);

select throws_ok(
  format($$select public.delete_site_collection(%L, null)$$, t14.id('r_doomed')),
  'already_deleted',
  'deleting the same receipt twice is refused'
);

select is(
  (select count(*) from public.site_collections where id = t14.id('r_doomed')),
  0::bigint,
  'a soft-deleted receipt is invisible, to the admin too'
);

select tests.reset_role();

-- ---------------------------------------------------------------------------
-- 18-20: nothing may be hard-deleted, and the RPC is reachable only by a
-- signed-in user, through RLS.
-- ---------------------------------------------------------------------------

select is(
  (
    select count(*)
    from pg_policies
    where schemaname = 'public'
      and tablename in ('collection_buckets', 'site_collections', 'site_opening_balances')
      and cmd = 'DELETE'
  ),
  0::bigint,
  'no table in the cumulative layer has a delete policy: history is never erased'
);

select is(
  (
    select count(*)
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname = 'delete_site_collection'
      and p.prosecdef = false
  ),
  1::bigint,
  'public.delete_site_collection exists once as a security invoker wrapper'
);

select is(
  (
    select count(*)
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname = 'delete_site_collection'
      and has_function_privilege('authenticated', p.oid, 'execute')
      and not has_function_privilege('anon', p.oid, 'execute')
  ),
  1::bigint,
  'only an authenticated caller may execute the receipt soft-delete'
);

select finish();
rollback;
