import 'package:flutter_test/flutter_test.dart';
import 'package:gawda_app/core/csv/csv.dart';

void main() {
  group('encodeCsv', () {
    test('a plain row is written unquoted, CRLF-terminated', () {
      expect(
        encodeCsv(
          ['a', 'b'],
          [
            ['1', '2'],
          ],
        ),
        'a,b\r\n1,2\r\n',
      );
    });

    test('an empty list still writes the header', () {
      expect(encodeCsv(['a', 'b'], []), 'a,b\r\n');
    });

    test('a field with a comma is quoted', () {
      expect(
        encodeCsv(
          ['x'],
          [
            ['1,2'],
          ],
        ),
        'x\r\n"1,2"\r\n',
      );
    });

    test('a quote is doubled inside a quoted field', () {
      expect(
        encodeCsv(
          ['x'],
          [
            ['say "hi"'],
          ],
        ),
        'x\r\n"say ""hi"""\r\n',
      );
    });

    test('a field with a newline is quoted and keeps it', () {
      expect(
        encodeCsv(
          ['x'],
          [
            ['a\nb'],
          ],
        ),
        'x\r\n"a\nb"\r\n',
      );
      expect(
        encodeCsv(
          ['x'],
          [
            ['a\r\nb'],
          ],
        ),
        'x\r\n"a\r\nb"\r\n',
      );
    });

    test('a field that could start a formula is made text', () {
      for (final risky in ['=1+1', '+1', '@SUM(A1)', '\tx', '-2+3+cmd|x']) {
        final line = encodeCsv(
          ['x'],
          [
            [risky],
          ],
        ).split('\r\n')[1];
        expect(line.replaceAll('"', ''), startsWith("'"), reason: risky);
      }
    });

    test('a plain signed number is left as a number', () {
      // The remaining figure is signed; escaping it would turn it into text.
      expect(
        encodeCsv(
          ['x'],
          [
            ['-120.00'],
          ],
        ),
        'x\r\n-120.00\r\n',
      );
      expect(
        encodeCsv(
          ['x'],
          [
            ['-5'],
          ],
        ),
        'x\r\n-5\r\n',
      );
    });

    test('Arabic text passes through unchanged', () {
      expect(
        encodeCsv(
          ['الموقع'],
          [
            ['برج الشمال'],
          ],
        ),
        'الموقع\r\nبرج الشمال\r\n',
      );
    });

    test('a row with the wrong number of fields is refused', () {
      // A silent column shift in a financial export is worse than a crash.
      expect(
        () => encodeCsv(
          ['a', 'b'],
          [
            ['1'],
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => encodeCsv(
          ['a'],
          [
            ['1', '2'],
          ],
        ),
        throwsArgumentError,
      );
    });
  });
}
