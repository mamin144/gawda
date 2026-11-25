begin;
\set tests_in_transaction true
\ir _helpers.sql

select plan(21);

-- P6: the dashboards read three aggregate functions. They must be SECURITY
-- INVOKER so RLS scopes every row to the caller (a site user sees only their
-- own site), stable so the planner can reuse them, and executable by
-- authenticated only. Money must leave the database as text: PostgREST
-- serializes numeric as a JSON number, and the Flutter app reads amounts as
-- String.
-- Function properties are read from pg_proc rather than through has_function()
-- so one assertion covers existence, volatility and the security mode.

select is(
  (
    select count(*)
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname = 'certificate_status_counts'
      and p.provolatile = 's'
      and p.prosecdef = false
  ),
  1::bigint,
  'certificate_status_counts exists once as a stable security invoker function'
);

select is(
  (
    select count(*)
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname = 'certificate_period_sums'
      and p.provolatile = 's'
      and p.prosecdef = false
  ),
  1::bigint,
  'certificate_period_sums exists once as a stable security invoker function'
);

select is(
  (
    select count(*)
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname = 'sites_missing_certificate'
      and p.provolatile = 's'
      and p.prosecdef = false
  ),
  1::bigint,
  'sites_missing_certificate exists once as a stable security invoker function'
);

-- An amount returned as numeric would reach the Flutter app as a JSON number
-- and throw on `json['total_amount'] as String`.
select ok(
  (
    select pg_get_function_result(p.oid) like '%total_amount text%'
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname = 'certificate_period_sums'
  ),
  'certificate_period_sums returns total_amount as text, never numeric'
);

select is(
  (
    select count(*)
    from pg_indexes
    where schemaname = 'public'
      and tablename = 'certificates'
      and indexdef like '%period_year, period_month, period_half%'
      and indexdef not like '%site_id%'
  ),
  1::bigint,
  'exactly one certificates index leads with the three period columns'
);

select ok(
  (
    select bool_and(indexdef like '%WHERE (deleted_at IS NULL)%')
    from pg_indexes
    where schemaname = 'public'
      and tablename = 'certificates'
      and indexdef like '%period_year, period_month, period_half%'
      and indexdef not like '%site_id%'
  ),
  'the period index excludes soft-deleted certificates'
);

-- anon must not read aggregates: the dashboards are behind authentication.
select ok(
  has_function_privilege('authenticated', 'public.certificate_status_counts(integer, integer, integer, uuid)', 'execute')
    and not has_function_privilege('anon', 'public.certificate_status_counts(integer, integer, integer, uuid)', 'execute'),
  'certificate_status_counts is executable by authenticated only'
);

select ok(
  has_function_privilege('authenticated', 'public.certificate_period_sums(integer, integer, integer, uuid)', 'execute')
    and not has_function_privilege('anon', 'public.certificate_period_sums(integer, integer, integer, uuid)', 'execute'),
  'certificate_period_sums is executable by authenticated only'
);

select ok(
  has_function_privilege('authenticated', 'public.sites_missing_certificate(integer, integer, integer)', 'execute')
    and not has_function_privilege('anon', 'public.sites_missing_certificate(integer, integer, integer)', 'execute'),
  'sites_missing_certificate is executable by authenticated only'
);

-- ---------------------------------------------------------------------------
-- Behaviour. The aggregates are SECURITY INVOKER, so the only proof that a
-- site user is scoped to their own sites is a call made as that user. The
-- read-only MCP role cannot execute these functions (execute is revoked from
-- public), so this is also the only place the answers can be checked.
--
-- The fixture period is 2099-07 first half, far from any real data, so the
-- status counts (which are not per site and therefore cannot be filtered by
-- a fixture code) are exact.
-- ---------------------------------------------------------------------------
create schema t13;

create function t13.id(name text) returns uuid
language sql stable as $$ select current_setting('t13.' || name)::uuid $$;

grant usage on schema t13 to authenticated;
grant execute on all functions in schema t13 to authenticated;

select set_config('t13.admin', tests.create_user('t13-admin@example.test', 'admin')::text, true);
select set_config('t13.s1', tests.create_user('t13-s1@example.test', 'site_user')::text, true);

select set_config('t13.site1', gen_random_uuid()::text, true);
select set_config('t13.site2', gen_random_uuid()::text, true);
select set_config('t13.site3', gen_random_uuid()::text, true);
select set_config('t13.site4', gen_random_uuid()::text, true);
select set_config('t13.site5', gen_random_uuid()::text, true);

-- site3 and site5 are archived: the trigger derives archived_at from is_active.
insert into public.sites (id, code, name, is_active) values
  (t13.id('site1'), 'T13-SITE-1', 'T13 Site 1', true),
  (t13.id('site2'), 'T13-SITE-2', 'T13 Site 2', true),
  (t13.id('site3'), 'T13-SITE-3', 'T13 Site 3', false),
  (t13.id('site4'), 'T13-SITE-4', 'T13 Site 4', true),
  (t13.id('site5'), 'T13-SITE-5', 'T13 Site 5', false);

-- The site user reaches site1 and site4 only.
insert into public.user_sites (user_id, site_id) values
  (t13.id('s1'), t13.id('site1')),
  (t13.id('s1'), t13.id('site4'));

select set_config('t13.c1_live', gen_random_uuid()::text, true);
select set_config('t13.c1_deleted', gen_random_uuid()::text, true);
select set_config('t13.c2_draft', gen_random_uuid()::text, true);
select set_config('t13.c3_approved', gen_random_uuid()::text, true);

-- 2099-07-10 is period (2099, 7, 1). site1 also carries a soft-deleted
-- certificate in the same period: it must count toward nothing.
insert into public.certificates
  (id, site_id, certificate_date, amount, status, created_by, deleted_at, deleted_by) values
  (t13.id('c1_live'),     t13.id('site1'), '2099-07-10', 100.00, 'in_review', t13.id('s1'),    null,  null),
  (t13.id('c1_deleted'),  t13.id('site1'), '2099-07-12', 999.00, 'draft',     t13.id('s1'),    now(), t13.id('admin')),
  (t13.id('c2_draft'),    t13.id('site2'), '2099-07-10',  50.00, 'draft',     t13.id('admin'), null,  null),
  (t13.id('c3_approved'), t13.id('site3'), '2099-07-10', 777.00, 'approved',  t13.id('admin'), null,  null);

-- 10-12, 14, 15, 17-20: the admin's view.
select tests.act_as(t13.id('admin'));

select results_eq(
  $$select site_code from public.certificate_period_sums(2099, 7, 1) where site_code like 'T13-%'$$,
  $$values ('T13-SITE-1'::text), ('T13-SITE-2'), ('T13-SITE-4')$$,
  'the comparison has one row per non-archived site, ordered by code'
);

select results_eq(
  $$select certificate_count, total_amount from public.certificate_period_sums(2099, 7, 1)
    where site_code = 'T13-SITE-1'$$,
  $$values (1::bigint, '100.00'::text)$$,
  'a soft-deleted certificate counts toward neither the sum nor the count'
);

select results_eq(
  $$select certificate_count, total_amount from public.certificate_period_sums(2099, 7, 1)
    where site_code = 'T13-SITE-4'$$,
  $$values (0::bigint, '0'::text)$$,
  'a site with nothing in the period returns an explicit zero'
);

select results_eq(
  $$select site_code, certificate_count from public.certificate_period_sums(
      2099, 7, 1, (select id from public.sites where code = 'T13-SITE-2'))$$,
  $$values ('T13-SITE-2'::text, 1::bigint)$$,
  'p_site_id narrows the comparison to that site alone'
);

-- The status panel counts every certificate the caller can see in the period,
-- including one on an archived site, so it agrees with the review queue the
-- admin clicks through to. The soft-deleted draft is counted nowhere.
select set_eq(
  $$select status::text, certificate_count from public.certificate_status_counts(2099, 7, 1)$$,
  $$values ('in_review', 1::bigint), ('draft', 1::bigint), ('approved', 1::bigint)$$,
  'the status counts cover the period and exclude the soft-deleted certificate'
);

select results_eq(
  $$select has_draft from public.sites_missing_certificate(2099, 7, 1) where site_code = 'T13-SITE-4'$$,
  $$values (false)$$,
  'an active site with no certificate is missing, with no draft'
);

select results_eq(
  $$select has_draft from public.sites_missing_certificate(2099, 7, 1) where site_code = 'T13-SITE-2'$$,
  $$values (true)$$,
  'a site whose only certificate is a draft is missing, with has_draft true'
);

select is(
  (select count(*) from public.sites_missing_certificate(2099, 7, 1) where site_code = 'T13-SITE-1'),
  0::bigint,
  'a site with a live non-draft certificate is not missing'
);

select is(
  (select count(*) from public.sites_missing_certificate(2099, 7, 1) where site_code = 'T13-SITE-5'),
  0::bigint,
  'an archived site is never reported as missing'
);

select tests.reset_role();

-- 13, 16, 21: the site user's view. No site argument is passed; RLS scopes it.
select tests.act_as(t13.id('s1'));

select results_eq(
  $$select site_code from public.certificate_period_sums(2099, 7, 1) where site_code like 'T13-%'$$,
  $$values ('T13-SITE-1'::text), ('T13-SITE-4')$$,
  'a site user sees only their own sites, with no site filter passed'
);

select set_eq(
  $$select status::text, certificate_count from public.certificate_status_counts(2099, 7, 1)$$,
  $$values ('in_review', 1::bigint)$$,
  'a site user''s status counts cover only their own sites'
);

select results_eq(
  $$select site_code from public.sites_missing_certificate(2099, 7, 1) where site_code like 'T13-%'$$,
  $$values ('T13-SITE-4'::text)$$,
  'a site user''s missing list covers only their own sites'
);

select tests.reset_role();

select finish();
rollback;
