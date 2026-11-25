import '../../../../core/error/result.dart';
import '../entities/audit_entry.dart';

/// Read-only access to the append-only audit log.
abstract interface class AuditRepository {
  /// Newest rows first, optionally narrowed to one [entity] and one
  /// [entityId], paged by [limit]/[offset].
  Future<Result<List<AuditEntry>>> list({
    String? entity,
    String? entityId,
    int limit = 50,
    int offset = 0,
  });
}
