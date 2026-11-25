import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/repositories/audit_repository.dart';
import '../models/audit_log_row.dart';
import '../services/audit_service.dart';

class AuditRepositoryImpl implements AuditRepository {
  AuditRepositoryImpl(this._service);

  final AuditService _service;

  @override
  Future<Result<List<AuditEntry>>> list({
    String? entity,
    String? entityId,
    int limit = 50,
    int offset = 0,
  }) => _guard(() async {
    final rows = await _service.fetchLogs(
      entity: entity,
      entityId: entityId,
      limit: limit,
      offset: offset,
    );
    return rows
        .map((row) => AuditLogRow.fromJson(row).toDomain())
        .toList(growable: false);
  });

  Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Right(await body());
    } catch (error) {
      return Left(mapExceptionToFailure(error));
    }
  }
}
