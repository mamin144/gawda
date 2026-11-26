-- Editing an opening balance aborted with 42703 "record old has no field
-- deleted_at": the soft-delete guard tested old.deleted_at in one flat
-- expression, and plpgsql evaluates the whole expression even when the
-- table-name test in front of it is false. site_opening_balances has no
-- deleted_at column, so every update of it failed inside the audit trigger.
-- Nesting the test means the column is only ever read for site_collections.
--
-- This never fired before because `authenticated` could not update that
-- table at all (see 20261126090000_opening_balance_upsert_grant.sql).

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
    if tg_table_name = 'site_collections' then
      -- Only the soft delete performed by private.delete_site_collection is
      -- skipped here; that function writes its own, richer audit row. Any
      -- other soft delete is audited below as the update it is.
      if old.deleted_at is null and new.deleted_at is not null
         and coalesce(current_setting('app.soft_delete_audited', true), '') = 'on' then
        return new;
      end if;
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

revoke execute on function private.audit_finance_write() from public, anon, authenticated;
