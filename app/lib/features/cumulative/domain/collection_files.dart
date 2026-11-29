import '../../certificates/domain/certificate_files.dart';

/// Where the letter scan behind a collection receipt lives in storage.
///
/// The letter sits in the same private `certificates` bucket as a certificate
/// scan, under the same five segments the bucket's object policies and
/// `private.collection_attachment_path_matches` both read:
///
///   site_id / year / month / half / name
///
/// with the year, month and half taken from the receipt's own `collected_on`.
/// So this delegates to [buildStoragePath] instead of deriving the shape a
/// second time. That is the first and deliberate import of
/// `features/certificates` inside `features/cumulative`: the rule is enforced
/// in Postgres in one place, and it belongs in Dart in one place too. A second
/// copy would be a path a site user cannot insert.
String buildCollectionStoragePath({
  required String siteId,
  required DateTime collectedOn,
  required String fileName,
  required String Function() newId,
}) => buildStoragePath(
  siteId: siteId,
  certificateDate: collectedOn,
  fileName: fileName,
  newId: newId,
);
