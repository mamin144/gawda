-- The figures a site declares, kept beside the figures the database computes.
--
-- The owner asked for the site to enter its own cumulative figures even though
-- the system computes its own: the site counts one way, the owner counts
-- another, and the review page is where the gap between the two shows up.
-- Nothing in the reporting layer reads these columns. They exist so the admin
-- can see the difference, never to feed a total.
--
-- Both are nullable: a site that leaves the box empty simply declares nothing.
-- Both refuse a negative value. Money stays numeric(18,2), as everywhere else.

alter table public.certificates
  add column declared_tests_total numeric(18,2)
    check (declared_tests_total >= 0);

comment on column public.certificates.declared_tests_total is 'The cumulative tests figure the site itself declares with this certificate, as the owner asked ("هسيب اليوزر يدخل اجماليه عادي لان هو بيحسب بطريقته كموقع وانا بحسب بطريقتي"). No total reads it: site_cumulative_totals and quality_grand_total compute their own. Null means the site declared nothing.';

alter table public.site_collections
  add column declared_collected_total numeric(18,2)
    check (declared_collected_total >= 0);

comment on column public.site_collections.declared_collected_total is 'The cumulative collected figure the site itself declares with this receipt. No total reads it: the collected figure comes from the opening balance plus the receipts that count as collected. Null means the site declared nothing.';

-- A column-scoped grant names every column the caller may write, so adding a
-- column means re-issuing the whole list. Re-issuing is additive and idempotent.
grant insert (site_id, certificate_date, amount, notes, declared_tests_total)
  on table public.certificates to authenticated;
grant update (certificate_date, amount, notes, declared_tests_total)
  on table public.certificates to authenticated;

grant insert (site_id, bucket, amount, collected_on, reference, notes, declared_collected_total)
  on table public.site_collections to authenticated;
grant update (bucket, amount, collected_on, reference, notes, declared_collected_total)
  on table public.site_collections to authenticated;
