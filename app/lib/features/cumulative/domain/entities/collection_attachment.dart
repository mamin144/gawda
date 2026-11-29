import 'package:freezed_annotation/freezed_annotation.dart';

part 'collection_attachment.freezed.dart';

/// The letter scan behind one collection receipt.
///
/// `public.collection_attachments` also carries `uploaded_by` and the
/// soft-delete columns. Those are the owner's side of the table: a client is
/// granted select and insert only, and never names `uploaded_by`, which its own
/// column default fills. So the entity carries what a client reads back about
/// its own file and nothing more. Soft-deleted letters never reach it.
@freezed
abstract class CollectionAttachment with _$CollectionAttachment {
  const factory CollectionAttachment({
    required String id,
    required String collectionId,
    required String storagePath,
    required String fileName,
    required String mime,
    required int sizeBytes,
    required String sha256,
    required DateTime uploadedAt,
  }) = _CollectionAttachment;
}
