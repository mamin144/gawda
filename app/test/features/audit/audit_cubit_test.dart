import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gawda_app/core/error/app_failure.dart';
import 'package:gawda_app/features/audit/domain/entities/audit_entry.dart';
import 'package:gawda_app/features/audit/domain/repositories/audit_repository.dart';
import 'package:gawda_app/features/audit/presentation/bloc/audit_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockAuditRepository extends Mock implements AuditRepository {}

void main() {
  late MockAuditRepository repo;

  AuditEntry entry(int id) => AuditEntry(
    id: id,
    action: 'approve_for_signing',
    entity: 'certificate',
    entityId: 'e-$id',
    createdAt: DateTime(2026, 11, 25),
  );

  setUp(() {
    repo = MockAuditRepository();
  });

  blocTest<AuditCubit, AuditState>(
    'load emits Loading then Loaded',
    build: () {
      when(
        () => repo.list(entity: null, limit: 2, offset: 0),
      ).thenAnswer((_) async => Right([entry(1)]));
      return AuditCubit(repo, pageSize: 2);
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<AuditLoading>(), isA<AuditLoaded>()],
    verify: (cubit) {
      final state = cubit.state as AuditLoaded;
      expect(state.entries.map((entry) => entry.id), [1]);
      expect(state.entity, isNull);
    },
  );

  blocTest<AuditCubit, AuditState>(
    'hasMore is true when the page is full',
    build: () {
      when(
        () => repo.list(entity: null, limit: 2, offset: 0),
      ).thenAnswer((_) async => Right([entry(1), entry(2)]));
      return AuditCubit(repo, pageSize: 2);
    },
    act: (cubit) => cubit.load(),
    verify: (cubit) {
      expect((cubit.state as AuditLoaded).hasMore, isTrue);
    },
  );

  blocTest<AuditCubit, AuditState>(
    'loadMore appends the next page',
    build: () {
      when(
        () => repo.list(entity: null, limit: 2, offset: 0),
      ).thenAnswer((_) async => Right([entry(1), entry(2)]));
      when(
        () => repo.list(entity: null, limit: 2, offset: 2),
      ).thenAnswer((_) async => Right([entry(3)]));
      return AuditCubit(repo, pageSize: 2);
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.loadMore();
    },
    expect: () => [
      isA<AuditLoading>(),
      isA<AuditLoaded>(),
      isA<AuditLoaded>(),
      isA<AuditLoaded>(),
    ],
    verify: (cubit) {
      final state = cubit.state as AuditLoaded;
      expect(state.entries.map((entry) => entry.id), [1, 2, 3]);
      expect(state.hasMore, isFalse);
      expect(state.loadingMore, isFalse);
    },
  );

  blocTest<AuditCubit, AuditState>(
    'setEntity re-queries with the entity filter',
    build: () {
      when(
        () => repo.list(entity: 'certificate', limit: 2, offset: 0),
      ).thenAnswer((_) async => Right([entry(1)]));
      return AuditCubit(repo, pageSize: 2);
    },
    act: (cubit) => cubit.setEntity('certificate'),
    expect: () => [isA<AuditLoaded>()],
    verify: (cubit) {
      expect((cubit.state as AuditLoaded).entity, 'certificate');
      verify(
        () => repo.list(entity: 'certificate', limit: 2, offset: 0),
      ).called(1);
    },
  );

  blocTest<AuditCubit, AuditState>(
    'a failed first page emits Error',
    build: () {
      when(
        () => repo.list(entity: null, limit: 2, offset: 0),
      ).thenAnswer((_) async => const Left(ServerFailure()));
      return AuditCubit(repo, pageSize: 2);
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<AuditLoading>(), isA<AuditError>()],
  );

  blocTest<AuditCubit, AuditState>(
    'a stale page does not replace a newer filter result',
    build: () {
      when(
        () => repo.list(entity: null, limit: 2, offset: 0),
      ).thenAnswer((_) async => Right([entry(1)]));
      when(() => repo.list(entity: 'certificate', limit: 2, offset: 0)).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 60));
        return Right([entry(9)]);
      });
      when(
        () => repo.list(entity: 'site', limit: 2, offset: 0),
      ).thenAnswer((_) async => Right([entry(5)]));
      return AuditCubit(repo, pageSize: 2);
    },
    act: (cubit) async {
      await cubit.load();
      final stale = cubit.setEntity('certificate');
      final fresh = cubit.setEntity('site');
      await Future.wait([stale, fresh]);
    },
    verify: (cubit) {
      final state = cubit.state as AuditLoaded;
      expect(state.entries.map((entry) => entry.id), [5]);
      expect(state.entity, 'site');
    },
  );

  blocTest<AuditCubit, AuditState>(
    'a failed extra page keeps the entries and reports the failure',
    build: () {
      when(
        () => repo.list(entity: null, limit: 2, offset: 0),
      ).thenAnswer((_) async => Right([entry(1), entry(2)]));
      when(
        () => repo.list(entity: null, limit: 2, offset: 2),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      return AuditCubit(repo, pageSize: 2);
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.loadMore();
    },
    verify: (cubit) {
      final state = cubit.state as AuditLoaded;
      expect(state.entries.map((entry) => entry.id), [1, 2]);
      expect(state.hasMore, isTrue);
      expect(state.loadingMore, isFalse);
      expect(state.loadMoreError, const NetworkFailure());
    },
  );
}
