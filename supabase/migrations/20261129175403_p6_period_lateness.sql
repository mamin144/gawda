-- Lateness by due day, and the period sums in name order.
--
-- The owner gave "late" real due days (Q26): a certificate for the first half
-- of a month (days 1-15) is due on the 18th of that month, one for the second
-- half (16-end) on the 3rd of the next. Lateness is information for the owner
-- ("يدينى زى معلومه"); nothing here blocks a submission.
--
-- Dates are compared in Africa/Cairo, where the sites work: a certificate
-- submitted at 01:00 Cairo time on the 19th is late although it is still the
-- 18th in UTC. A period whose due day has not come is never late.
--
-- "Submitted late" reads the certificate's current submitted_at, so a
-- certificate returned and re-submitted after the due day shows as late.
--
-- The owner asked for ordering and search by site name (Q27, Q24), so
-- certificate_period_sums is re-created ordered by name. Its signature, return
-- type and grants are unchanged (create or replace keeps the grants).
--
-- Both functions are security invoker with an empty search_path: RLS decides
-- which sites come back, exactly as for the other period aggregates.

create function public.period_due_date(p_year integer, p_month integer, p_half integer)
returns date
language sql
immutable
security invoker
set search_path = ''
as $$
  select case
    when p_half = 1 then make_date(p_year, p_month, 18)
    else (make_date(p_year, p_month, 1) + interval '1 month' + interval '2 days')::date
  end;
$$;

comment on function public.period_due_date(integer, integer, integer) is
  'Due day of a half-month certificate (Q26): the 18th for the first half, '
  'the 3rd of the next month for the second.';

create function public.period_lateness(p_year integer, p_month integer, p_half integer)
returns table (
  site_id uuid,
  site_code text,
  site_name text,
  due_on date,
  lateness text,
  submitted_at timestamptz,
  has_draft boolean
)
language sql
stable
security invoker
set search_path = ''
as $$
  select
    s.id,
    s.code,
    s.name,
    d.due_on,
    case when live.certificate_id is null then 'not_submitted' else 'submitted_late' end,
    live.submitted_at,
    coalesce(draft.has_draft, false)
  from public.sites s
  cross join (select public.period_due_date(p_year, p_month, p_half) as due_on) d
  left join lateral (
    select c.id as certificate_id, c.submitted_at
    from public.certificates c
    where c.site_id = s.id
      and c.deleted_at is null
      and c.period_year = p_year
      and c.period_month = p_month
      and c.period_half = p_half
      and c.status <> 'draft'
    limit 1
  ) live on true
  left join lateral (
    select bool_or(c.status = 'draft') as has_draft
    from public.certificates c
    where c.site_id = s.id
      and c.deleted_at is null
      and c.period_year = p_year
      and c.period_month = p_month
      and c.period_half = p_half
  ) draft on true
  where s.archived_at is null
    and s.is_active
    and (
      (live.certificate_id is null
        and (now() at time zone 'Africa/Cairo')::date > d.due_on)
      or (live.certificate_id is not null
        and (live.submitted_at at time zone 'Africa/Cairo')::date > d.due_on)
    )
  order by s.name, s.code;
$$;

comment on function public.period_lateness(integer, integer, integer) is
  'Sites late for a half-month period (Q26): not_submitted when nothing past '
  'draft exists after the due day, submitted_late when submitted after it. '
  'Information only; dates in Africa/Cairo.';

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
  order by s.name, s.code;
$$;

revoke execute on function public.period_due_date(integer, integer, integer) from public, anon;
grant execute on function public.period_due_date(integer, integer, integer) to authenticated;

revoke execute on function public.period_lateness(integer, integer, integer) from public, anon;
grant execute on function public.period_lateness(integer, integer, integer) to authenticated;
