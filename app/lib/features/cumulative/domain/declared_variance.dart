import 'money_minor_units.dart';

/// How a figure a site declares compares with the one the database computes.
///
/// This is information for the reader. It never fails a validator and never
/// blocks a save: a site may legitimately declare a figure the system does not
/// know yet, and the admin decides what the gap means.
sealed class DeclaredVariance {
  const DeclaredVariance();
}

/// The site left the declared figure empty.
final class NoDeclaredFigure extends DeclaredVariance {
  const NoDeclaredFigure();
}

/// The declared figure equals the computed one to the piastre.
final class Matches extends DeclaredVariance {
  const Matches();
}

/// The declared figure differs from the computed one.
final class Differs extends DeclaredVariance {
  const Differs(this.signedMinorUnits);

  /// Declared minus computed, in piastres. Positive when the site declares
  /// more than the system computed.
  final int signedMinorUnits;

  @override
  bool operator ==(Object other) => other is Differs && other.signedMinorUnits == signedMinorUnits;

  @override
  int get hashCode => signedMinorUnits.hashCode;
}

/// One side is not a plain decimal amount (grouping separators, Arabic-Indic
/// digits, more than two decimals, free text), so no comparison is possible.
final class Unreadable extends DeclaredVariance {
  const Unreadable();
}

/// Compares [declared] against [computed] in integer minor units.
///
/// No `double` and no `num.parse`: both sides go through
/// [amountToSignedMinorUnits], whose [FormatException] becomes [Unreadable]
/// rather than escaping into the widget tree.
DeclaredVariance declaredVariance({required String? declared, required String computed}) {
  if (declared == null || declared.trim().isEmpty) return const NoDeclaredFigure();
  try {
    final difference = amountToSignedMinorUnits(declared) - amountToSignedMinorUnits(computed);
    return difference == 0 ? const Matches() : Differs(difference);
  } on FormatException {
    return const Unreadable();
  }
}
