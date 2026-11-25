import 'package:flutter/material.dart';

/// Groups the whole part of an exact decimal string in threes.
///
/// The string is never parsed into a number: money crosses every layer as text
/// (AGENTS.md), and `double.parse` on a figure the owner signs is exactly the
/// rounding this project forbids. Anything that is not a plain decimal is
/// returned untouched rather than mangled.
String groupMoneyDigits(String amount) {
  final trimmed = amount.trim();
  if (trimmed.isEmpty) return trimmed;

  final negative = trimmed.startsWith('-');
  final body = negative ? trimmed.substring(1) : trimmed;
  final dot = body.indexOf('.');
  final whole = dot == -1 ? body : body.substring(0, dot);
  final fraction = dot == -1 ? '' : body.substring(dot);

  bool allDigits(String part) => part.codeUnits.every((unit) => unit >= 0x30 && unit <= 0x39);

  final isPlainDecimal =
      whole.isNotEmpty && allDigits(whole) && allDigits(fraction.replaceFirst('.', ''));
  if (!isPlainDecimal) return trimmed;

  final grouped = StringBuffer();
  for (var index = 0; index < whole.length; index++) {
    if (index > 0 && (whole.length - index) % 3 == 0) grouped.write(',');
    grouped.write(whole[index]);
  }
  return '${negative ? '-' : ''}$grouped$fraction';
}

/// One money figure, grouped for reading and always laid out left to right so
/// the minus sign of an overpaid site stays in front of the digits in an RTL
/// screen.
class MoneyText extends StatelessWidget {
  const MoneyText(this.amount, {super.key, this.style, this.semanticsLabel});

  final String amount;
  final TextStyle? style;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Text(
    groupMoneyDigits(amount),
    style: style,
    textDirection: TextDirection.ltr,
    semanticsLabel: semanticsLabel,
  );
}
