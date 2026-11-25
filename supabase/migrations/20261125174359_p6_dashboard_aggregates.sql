-- P6: read-only period aggregates for the admin and site dashboards.
--
-- All three functions are SECURITY INVOKER on purpose: RLS on public.sites and
-- public.certificates then scopes every row to the caller, so an admin sees
-- every site and a site user sees only the sites in their user_sites rows.
-- Site isolation stays in the database (PROJECT_PLAN.md section 3) and the app
-- never passes a site filter to enforce it.
--
-- Amounts leave as text. PostgREST serializes numeric as a JSON number, and
-- the Flutter app reads every money value as String; a numeric return type
-- would compile and pass every widget test, then throw on the device.
--
-- These are raw sums of entered amounts for one period only. No cumulative
-- total, amount required from a site, budget or any other derived financial
-- figure is computed here; those wait for gate G1 (PROJECT_PLAN.md section 13).

-- ---------------------------------------------------------------------------
-- Index: every aggregate below filters on the three generated period columns.
-- Partial, because a soft-deleted certificate never counts toward a period.
-- ---------------------------------------------------------------------------
create index if not exists certificates_period_idx
on public.certificates (period_year, period_month, period_half)
where deleted_at is null;

-- ---------------------------------------------------------------------------
-- How many certificates sit in each status in one period.
-- A status with no certificate returns no row; the app renders the zero.
-- ---------------------------------------------------------------------------
create or replace function public.certificate_status_counts(
  p_year integer,
  p_month integer,
  p_half integer,
  p_site_id uuid default null
)
returns table (status public.certificate_status, certificate_count bigint)
language sql
stable
security invoker
set search_path = ''
as $$
  select c.status, count(*)
  from public.certificates c
  where c.deleted_at is null
    and c.period_year = p_year
    and c.period_month = p_month
    and c.period_half = p_half
    and (p_site_id is null or c.site_id = p_site_id)
  group by c.status
  order by c.status;
$$;

comment on function public.certificate_status_counts(integer, integer, integer, uuid) is
  'Certificate counts per status for one half-month period, scoped by RLS.';

-- ---------------------------------------------------------------------------
-- Raw sum of the amounts entered per site in one period.
-- LEFT JOIN: a site with no certificate in the period still returns a row at
-- count 0 and total 0, which is what makes the comparison readable.
-- ---------------------------------------------------------------------------
create or replace function public.certificate_period_sums(
  p_year integer,
  p_month integer,
  p_half integer,
  p_site_id uuid default null
)
returns table (
  site_id uuid,
  site_code text,
  site_name text,
  certificate_count bigint,
  total_amount text
)
language sql
stable
security invoker
set search_path = ''
as $$
  select s.id, s.code, s.name, count(c.id), coalesce(sum(c.amount), 0)::text
  from public.sites s
  left join public.certificates c
    on c.site_id = s.id
   and c.deleted_at is null
   and c.period_year = p_year
   and c.period_month = p_month
   and c.period_half = p_half
  where s.archived_at is null
    and (p_site_id is null or s.id = p_site_id)
  group by s.id, s.code, s.name
  order by s.code;
$$;

comment on function public.certificate_period_sums(integer, integer, integer, uuid) is
  'Raw sum of entered amounts per site for one half-month period, as text. '
  'Not a cumulative total and not an amount required from the site.';

-- ---------------------------------------------------------------------------
-- Active sites that still owe a certificate for the period: none at all, or
-- one that is still a draft and so has not reached the admin (Q26).
-- has_draft tells the two apart so the app can say which it is. It is
-- coalesced: bool_or over no rows is null, and the app reads a non-nullable
-- bool.
-- ---------------------------------------------------------------------------
create or replace function public.sites_missing_certificate(
  p_year integer,
  p_month integer,
  p_half integer
)
returns table (site_id uuid, site_code text, site_name text, has_draft boolean)
language sql
stable
security invoker
set search_path = ''
as $$
  select s.id, s.code, s.name, coalesce(bool_or(c.status = 'draft'), false)
  from public.sites s
  left join public.certificates c
    on c.site_id = s.id
   and c.deleted_at is null
   and c.period_year = p_year
   and c.period_month = p_month
   and c.period_half = p_half
  where s.archived_at is null
    and s.is_active
  group by s.id, s.code, s.name
  having count(c.id) filter (where c.status <> 'draft') = 0
  order by s.code;
$$;

comment on function public.sites_missing_certificate(integer, integer, integer) is
  'Active sites with no submitted certificate for the period; has_draft marks '
  'the ones whose certificate exists but was never sent.';

-- ---------------------------------------------------------------------------
-- Grants: the dashboards are behind authentication.
-- ---------------------------------------------------------------------------
revoke execute on function public.certificate_status_counts(integer, integer, integer, uuid) from public, anon;
revoke execute on function public.certificate_period_sums(integer, integer, integer, uuid) from public, anon;
revoke execute on function public.sites_missing_certificate(integer, integer, integer) from public, anon;

grant execute on function public.certificate_status_counts(integer, integer, integer, uuid) to authenticated;
grant execute on function public.certificate_period_sums(integer, integer, integer, uuid) to authenticated;
grant execute on function public.sites_missing_certificate(integer, integer, integer) to authenticated;
