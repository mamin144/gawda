-- A site records its own collection receipts.
--
-- The owner asked for the collections side to stop being the admin's alone
-- ("التحصيلات متبقاش مقفوله ع الادمن بس"). This opens the narrowest door that
-- satisfies it: a site may record money it actually received from the finance
-- authority, for a site it has access to, as a positive amount.
--
-- The other buckets stay the admin's. correction, rejected_receipt and surplus
-- are the owner's accounting, not the site's, and a negative amount is a
-- returned receipt, which is the same kind of entry. A site that over-declares
-- is corrected by the owner, not by itself.
--
-- There is deliberately no update and no delete policy for a site user. The
-- owner ruled that removing anything needs the owner's permission
-- ("علشان يحذف حاجه لازم ياخد برميشن مني"), and a receipt a site could rewrite
-- after the fact would make the collected figure unauditable.
--
-- site_collections_insert_admin stays as it is. Two permissive insert policies
-- are ORed, so the admin keeps the wider path.

create policy site_collections_insert_with_access
on public.site_collections for insert to authenticated
with check (
  (select private.has_site_access(site_id))
  and bucket = 'finance_authority'
  and amount > 0
);
