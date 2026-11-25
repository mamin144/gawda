-- Cumulative financial quality layer, part 2: the three figures.
--
-- The source workbook computes, per site:
--   إجمالي الاختبارات  CF = (D + E) + the monthly test columns since the cutoff
--   إجمالي المحصل      CG = (D + E) + شؤون مالية + تحت المراجعة + إيداعات التموين
--   المتبقي                 = CF - CG, signed
-- D + E is the historically closed portion: tested and paid. It sits on both
-- sides, so it cancels out of the remainder and only moves the two big
-- numbers the owner recognizes.
--
-- Every figure is a PostgreSQL sum and leaves as text. PostgREST serializes
-- numeric as a JSON number, and the Flutter app reads every money value as
-- String; a numeric return type would compile, pass every widget test, and
-- then throw on the device.
--
-- SECURITY INVOKER: the caller's RLS decides which sites and which rows are
-- summed, so a site user's grand total is the sum of their own sites and
-- nothing else. The functions never take a "which sites" argument for that
-- reason. See docs/superpowers/specs/2026-11-25-cumulative-financial-layer-design.md.

create index if not exists certificates_site_date_idx
on public.certificates (site_id, certificate_date)
where deleted_at is null;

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
  remaining text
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
    ((x.opening + x.approved) - (x.opening + x.collected))::text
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

comment on function public.site_cumulative_totals(uuid) is
  'The workbook''s CF, CG and CF - CG per site, cumulative. Approved '
  'certificates only; the pending amount is returned beside them. A draft, a '
  'soft-deleted row and anything dated on or before the site''s cutoff count '
  'toward nothing.';

create function public.quality_grand_total()
returns table (
  site_count bigint,
  tests_total text,
  collected_total text,
  remaining text,
  tests_pending text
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
    coalesce(sum(t.tests_pending::numeric), 0)::text
  from public.site_cumulative_totals() t
$$;

comment on function public.quality_grand_total() is
  'The owner''s الجودة اجمالي row, summed by the database over exactly the '
  'sites the caller may see. Replaces the workbook''s hand-maintained total '
  'row, whose tests formula stopped at May 2025 and undercounted by 5,634,024.';

create function public.site_collection_summary(p_site_id uuid)
returns table (
  bucket text,
  label_ar text,
  counts_as_collected boolean,
  receipt_count bigint,
  bucket_total text
)
language sql
stable
security invoker
set search_path = ''
as $$
  select
    cb.code,
    cb.label_ar,
    cb.counts_as_collected,
    count(sc.id),
    coalesce(sum(sc.amount), 0)::text
  from public.collection_buckets cb
  left join public.site_collections sc
    on sc.bucket = cb.code
   and sc.site_id = p_site_id
   and sc.deleted_at is null
   and sc.collected_on > coalesce(
         (select b.cutoff_date from public.site_opening_balances b
          where b.site_id = p_site_id),
         '-infinity'::date)
  group by cb.code, cb.label_ar, cb.counts_as_collected, cb.sort_order
  order by cb.sort_order
$$;

comment on function public.site_collection_summary(uuid) is
  'The breakdown behind one site''s collected figure, over the same '
  'post-cutoff window, every bucket listed including the empty ones, so a '
  'difference can be chased to a bucket the way the owner chases it today.';

revoke execute on function public.site_cumulative_totals(uuid) from public, anon;
revoke execute on function public.quality_grand_total() from public, anon;
revoke execute on function public.site_collection_summary(uuid) from public, anon;

grant execute on function public.site_cumulative_totals(uuid) to authenticated;
grant execute on function public.quality_grand_total() to authenticated;
grant execute on function public.site_collection_summary(uuid) to authenticated;
