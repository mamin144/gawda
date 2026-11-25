import 'package:supabase_flutter/supabase_flutter.dart';

/// Raw read access to `public.audit_logs`. Throws Supabase exceptions; the
/// repository maps them to `AppFailure`.
abstract interface class AuditService {
  /// Audit rows newest first, optionally narrowed to one [entity] and one
  /// [entityId], paged by [limit]/[offset].
  Future<List<Map<String, dynamic>>> fetchLogs({
    String? entity,
    String? entityId,
    int limit = 50,
    int offset = 0,
  });
}

class SupabaseAuditService implements AuditService {
  SupabaseAuditService(this._client);

  final SupabaseClient _client;

  static const _columns =
      'id, actor_id, action, entity, entity_id, before, after, reason, '
      'created_at, actor:profiles(full_name)';

  @override
  Future<List<Map<String, dynamic>>> fetchLogs({
    String? entity,
    String? entityId,
    int limit = 50,
    int offset = 0,
  }) async {
    var query = _client.from('audit_logs').select(_columns);
    if (entity != null) query = query.eq('entity', entity);
    if (entityId != null) query = query.eq('entity_id', entityId);
    final rows = await query
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .range(offset, offset + limit - 1);
    return rows.cast<Map<String, dynamic>>();
  }
}
