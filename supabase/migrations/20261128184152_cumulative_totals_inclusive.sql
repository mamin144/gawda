-- Two cumulative tests totals instead of one.
--
-- The owner asked to see the cumulative tests figure twice: once including the
-- certificates still under review and once without them
-- ("يظهرلى الاتنين، يظهرهالى مره شامله المراجعه ومره غير شامله المراجعه"), and
-- to keep the remainder a plain signed subtraction of the collected figure
-- ("انا عايز يجبلى المتبقى اللى هو اجمالى الاختبارات ناقص المحصل").
--
-- tests_total and remaining keep their meaning: approved work only, the
-- owner's official figures. The two new columns add the pending amount that
-- both functions already compute, so no extra scan of public.certificates is
-- needed. Changing the return type forces a drop and recreate, which also
-- drops the grants, so the revoke/grant block is re-issued at the end.
-- quality_grand_total depends on site_cumulative_totals, so it is dropped
-- first and recreated last.

drop function public.quality_grand_total();
drop function public.site_cumulative_totals(uuid);

create function public.site_cumulative_totals(p_site_id uuid default null)
returns table (
  site_id uuid,
  site_code text,
  site_name text,
  opening_settled text,
  opening_unsettled text,
  tests_since_cutoff text,
  tests_pending text,
  collected_since_cutoff text,
  tests_total text,
  collected_total text,
  remaining text,
  tests_total_inclusive text,
  remaining_inclusive text
)
language sql
stable
security invoker
set search_path = ''
as $$
  select
    x.id,
    x.code,
    x.name,
    x.opening::text,
    x.unsettled::text,
    x.approved::text,
    x.pending::text,
    x.collected::text,
    (x.opening + x.approved)::text,
    (x.opening + x.collected)::text,
    ((x.opening + x.approved) - (x.opening + x.collected))::text,
    (x.opening + x.approved + x.pending)::text,
    ((x.opening + x.approved + x.pending) - (x.opening + x.collected))::text
  from (
    select
      s.id,
      s.code,
      s.name,
      coalesce(b.settled_first + b.settled_second, 0) as opening,
      coalesce(b.works_to_cutoff - b.settled_first - b.settled_second, 0) as unsettled,
      coalesce(t.approved, 0) as approved,
      coalesce(t.pending, 0) as pending,
      coalesce(r.collected, 0) as collected
    from public.sites s
    left join public.site_opening_balances b on b.site_id = s.id
    -- The cutoff is exclusive: a row dated on it is already inside D and E.
    left join lateral (
      select
        sum(c.amount) filter (where c.status = 'approved') as approved,
        sum(c.amount) filter (
          where c.status in ('in_review', 'returned', 'awaiting_signature')
        ) as pending
      from public.certificates c
      where c.site_id = s.id
        and c.deleted_at is null
        and c.certificate_date > coalesce(b.cutoff_date, '-infinity'::date)
    ) t on true
    left join lateral (
      select sum(sc.amount) as collected
      from public.site_collections sc
      join public.collection_buckets cb on cb.code = sc.bucket
      where sc.site_id = s.id
        and sc.deleted_at is null
        and cb.counts_as_collected
        and sc.collected_on > coalesce(b.cutoff_date, '-infinity'::date)
    ) r on true
    where s.archived_at is null
      and (p_site_id is null or s.id = p_site_id)
  ) x
  order by x.code
$$;

comment on function public.site_cumulative_totals(uuid) is 'The workbook''s CF, CG and CF - CG per site, cumulative. tests_total and remaining count approved certificates only; tests_total_inclusive and remaining_inclusive add the amount still under review, which the owner asked to see beside the official figures. A draft, a soft-deleted row and anything dated on or before the site''s cutoff count toward nothing.';

create function public.quality_grand_total()
returns table (
  site_count bigint,
  tests_total text,
  collected_total text,
  remaining text,
  tests_pending text,
  tests_total_inclusive text,
  remaining_inclusive text
)
language sql
stable
security invoker
set search_path = ''
as $$
  select
    count(*),
    coalesce(sum(t.tests_total::numeric), 0)::text,
    coalesce(sum(t.collected_total::numeric), 0)::text,
    coalesce(sum(t.remaining::numeric), 0)::text,
    coalesce(sum(t.tests_pending::numeric), 0)::text,
    coalesce(sum(t.tests_total_inclusive::numeric), 0)::text,
    coalesce(sum(t.remaining_inclusive::numeric), 0)::text
  from public.site_cumulative_totals() t
$$;

comment on function public.quality_grand_total() is 'The owner''s الجودة اجمالي row, summed by the database over exactly the sites the caller may see, with and without the certificates under review. Replaces the workbook''s hand-maintained total row, whose tests formula stopped at May 2025 and undercounted by 5,634,024.';

revoke execute on function public.site_cumulative_totals(uuid) from public, anon;
revoke execute on function public.quality_grand_total() from public, anon;

grant execute on function public.site_cumulative_totals(uuid) to authenticated;
grant execute on function public.quality_grand_total() to authenticated;
