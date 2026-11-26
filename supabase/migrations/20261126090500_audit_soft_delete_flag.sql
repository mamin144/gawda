-- The audit trigger skipped every soft delete of a receipt, on the assumption
-- that private.delete_site_collection had already audited it. That holds only
-- for the RPC path: a soft delete written any other way (service_role, a
-- future server-side job, a manual fix) was never audited at all.
--
-- The RPC now announces itself with a transaction-local flag, and the trigger
-- stands aside only for that. Every other soft delete is audited as the plain
-- update it is.

create or replace function private.audit_finance_write()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_entity text;
  v_entity_id uuid;
  v_action text;
  v_before jsonb;
begin
  if tg_table_name = 'site_collections' then
    v_entity := 'site_collection';
    v_entity_id := new.id;
  else
    v_entity := 'site_opening_balance';
    v_entity_id := new.site_id;
  end if;

  if tg_op = 'INSERT' then
    v_action := 'insert_' || v_entity;
    v_before := null;
  else
    -- Only the soft delete performed by private.delete_site_collection is
    -- skipped here; that function writes its own, richer audit row.
    if tg_table_name = 'site_collections'
       and old.deleted_at is null and new.deleted_at is not null
       and coalesce(current_setting('app.soft_delete_audited', true), '') = 'on' then
      return new;
    end if;
    v_action := 'update_' || v_entity;
    v_before := to_jsonb(old);
  end if;

  perform private.write_audit(
    (select auth.uid()),
    v_action,
    v_entity,
    v_entity_id,
    v_before,
    to_jsonb(new),
    null
  );

  return new;
end;
$$;

create or replace function private.delete_site_collection(p_id uuid, p_reason text default null)
returns public.site_collections
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_old public.site_collections;
  v_new public.site_collections;
begin
  select * into v_old from public.site_collections where id = p_id for update;
  if not found then
    raise exception 'not_found';
  end if;

  if not (select private.is_admin()) then
    raise exception 'forbidden';
  end if;

  if v_old.deleted_at is not null then
    raise exception 'already_deleted';
  end if;

  -- Tells private.audit_finance_write() that this soft delete is audited
  -- below. The flag is transaction-local and cleared right after the update,
  -- so it never covers a second write in the same transaction.
  perform set_config('app.soft_delete_audited', 'on', true);

  update public.site_collections
  set deleted_at = now(), deleted_by = (select auth.uid())
  where id = p_id
  returning * into v_new;

  perform set_config('app.soft_delete_audited', 'off', true);

  perform private.write_audit(
    (select auth.uid()),
    'delete_site_collection',
    'site_collection',
    p_id,
    jsonb_build_object('bucket', v_old.bucket, 'amount', v_old.amount,
                       'collected_on', v_old.collected_on, 'reference', v_old.reference),
    jsonb_build_object('deleted_at', v_new.deleted_at, 'deleted_by', v_new.deleted_by),
    p_reason
  );

  return v_new;
end;
$$;

revoke execute on function private.audit_finance_write() from public, anon, authenticated;
