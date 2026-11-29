-- A site records a receipt together with its letter, all or nothing.
--
-- collection_attachments.collection_id must name an existing receipt, so a
-- client cannot write the letter's row before the receipt's. Written as two
-- calls, a letter refused after the receipt went in (a byte-identical scan,
-- which the global sha256 index rejects, or a dropped connection) would leave
-- a receipt that counts in collected_total with no letter behind it, and a
-- site user has no delete path to remove it. The owner ruled the letter
-- mandatory (Q22) and deletion theirs alone (Q21).
--
-- So both rows are written by one function call, which is one statement and
-- one transaction: either both stay or neither does. The file itself is
-- uploaded to Storage by the client before this call, so a failed upload
-- records nothing at all.
--
-- security invoker: every existing grant and policy still decides, exactly as
-- if the client had inserted the two rows itself (site access, positive
-- amount, finance_authority only, the letter path matching the receipt date).
-- The bucket is fixed here, so the caller never names it.
--
-- The receipt comes back with its money cast to text, as every money figure
-- leaves the database.

create function public.record_site_collection(
  p_site_id uuid,
  p_collected_on date,
  p_amount numeric,
  p_reference text,
  p_declared_collected_total numeric,
  p_storage_path text,
  p_file_name text,
  p_mime text,
  p_size_bytes integer,
  p_sha256 text
)
returns table (
  id uuid,
  site_id uuid,
  bucket text,
  amount text,
  collected_on date,
  reference text,
  notes text,
  declared_collected_total text
)
language plpgsql
volatile
security invoker
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_collection public.site_collections;
begin
  insert into public.site_collections
    (site_id, bucket, amount, collected_on, reference, declared_collected_total)
  values
    (p_site_id, 'finance_authority', p_amount, p_collected_on, p_reference,
     p_declared_collected_total)
  returning * into v_collection;

  insert into public.collection_attachments
    (collection_id, storage_path, file_name, mime, size_bytes, sha256)
  values
    (v_collection.id, p_storage_path, p_file_name, p_mime, p_size_bytes, p_sha256);

  return query select
    v_collection.id,
    v_collection.site_id,
    v_collection.bucket,
    v_collection.amount::text,
    v_collection.collected_on,
    v_collection.reference,
    v_collection.notes,
    v_collection.declared_collected_total::text;
end;
$$;

revoke execute on function public.record_site_collection(
  uuid, date, numeric, text, numeric, text, text, text, integer, text
) from public, anon;

grant execute on function public.record_site_collection(
  uuid, date, numeric, text, numeric, text, text, text, integer, text
) to authenticated;
