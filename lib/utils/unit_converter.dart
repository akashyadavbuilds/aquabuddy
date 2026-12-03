// lib/utils/unit_converter.dart

/// Converts between millilitres and US fluid ounces.
/// All intake is stored in ml internally.
class UnitConverter {
  static const double mlPerOz = 29.5735;

  /// Convert millilitres to US fluid ounces.
  static double mlToOz(double ml) => ml / mlPerOz;

  /// Convert US fluid ounces to millilitres.
  static double ozToMl(double oz) => oz * mlPerOz;

  /// Convert ml to oz, rounded to 1 decimal.
  static double mlToOzRounded(double ml) =>
      double.parse(mlToOz(ml).toStringAsFixed(1));

  /// Format an amount (always stored in ml) for display given the unit setting.
  static String formatAmount(int amountMl, bool isOz) {
    if (isOz) {
      return '${mlToOzRounded(amountMl.toDouble())} oz';
    } else {
      return '$amountMl ml';
    }
  }

  /// Format without units label.
  static String formatAmountRaw(int amountMl, bool isOz) {
    if (isOz) {
      return '${mlToOzRounded(amountMl.toDouble())}';
    } else {
      return '$amountMl';
    }
  }

  /// Parse display value back to ml. Returns null if parsing fails.
  static int? parseTwoMl(String input, bool inputIsOz) {
    final value = double.tryParse(input.trim());
    if (value == null || value <= 0) return null;
    if (inputIsOz) {
      return ozToMl(value).round();
    } else {
      return value.round();
    }
  }
}
