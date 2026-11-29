import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/features/cumulative/domain/collection_files.dart';

void main() {
  group('buildCollectionStoragePath', () {
    test('a letter dated after the fifteenth lands in the second half', () {
      expect(
        buildCollectionStoragePath(
          siteId: 'S',
          collectedOn: DateTime(2026, 11, 20),
          fileName: 'letter.pdf',
          newId: () => 'abc',
        ),
        'S/2026/11/2/abc.pdf',
      );
    });

    test('the fifteenth itself still belongs to the first half', () {
      expect(
        buildCollectionStoragePath(
          siteId: 'S',
          collectedOn: DateTime(2026, 11, 15),
          fileName: 'LETTER.PNG',
          newId: () => 'abc',
        ),
        'S/2026/11/1/abc.png',
      );
    });

    test('five segments, month and half unpadded, as the path check reads them', () {
      final path = buildCollectionStoragePath(
        siteId: 'S',
        collectedOn: DateTime(2026, 3, 2),
        fileName: 'letter.jpg',
        newId: () => 'abc',
      );

      expect(path.split('/'), ['S', '2026', '3', '1', 'abc.jpg']);
    });

    test('a name with no extension keeps the generated id alone', () {
      expect(
        buildCollectionStoragePath(
          siteId: 'S',
          collectedOn: DateTime(2026, 3, 2),
          fileName: 'letter',
          newId: () => 'abc',
        ),
        'S/2026/3/1/abc',
      );
    });
  });
}
