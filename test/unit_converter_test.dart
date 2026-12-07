// test/unit_converter_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:aquabuddy/utils/unit_converter.dart';

void main() {
  group('UnitConverter', () {
    test('mlToOz converts correctly', () {
      // 1 oz = 29.5735 ml, so 29.5735 ml = 1 oz
      expect(UnitConverter.mlToOz(29.5735), closeTo(1.0, 0.001));
      expect(UnitConverter.mlToOz(0), equals(0.0));
      expect(UnitConverter.mlToOz(500), closeTo(16.907, 0.01));
    });

    test('ozToMl converts correctly', () {
      expect(UnitConverter.ozToMl(1), closeTo(29.5735, 0.001));
      expect(UnitConverter.ozToMl(0), equals(0.0));
      expect(UnitConverter.ozToMl(8), closeTo(236.588, 0.01));
    });

    test('round-trip conversion preserves value', () {
      const originalMl = 500;
      final oz = UnitConverter.mlToOz(originalMl.toDouble());
      final backToMl = UnitConverter.ozToMl(oz);
      expect(backToMl, closeTo(originalMl.toDouble(), 0.01));
    });

    test('formatAmount shows ml correctly', () {
      expect(UnitConverter.formatAmount(250, false), equals('250 ml'));
      expect(UnitConverter.formatAmount(0, false), equals('0 ml'));
    });

    test('formatAmount shows oz correctly', () {
      // 250 ml ≈ 8.5 oz
      final result = UnitConverter.formatAmount(250, true);
      expect(result, contains('oz'));
      expect(result, contains('8.5'));
    });

    test('parseTwoMl parses ml input', () {
      expect(UnitConverter.parseTwoMl('250', false), equals(250));
      expect(UnitConverter.parseTwoMl('500', false), equals(500));
    });

    test('parseTwoMl parses oz input and converts to ml', () {
      // 1 oz = 29.5735 ml ≈ 30 when rounded
      final result = UnitConverter.parseTwoMl('1', true);
      expect(result, closeTo(30, 1));
    });

    test('parseTwoMl returns null for invalid input', () {
      expect(UnitConverter.parseTwoMl('', false), isNull);
      expect(UnitConverter.parseTwoMl('abc', false), isNull);
      expect(UnitConverter.parseTwoMl('-5', false), isNull);
      expect(UnitConverter.parseTwoMl('0', false), isNull);
    });

    test('changing unit does not change stored ml amount', () {
      // Stored value is always in ml; formatting changes but stored is same
      const storedMl = 350;
      final mlDisplay = UnitConverter.formatAmount(storedMl, false);
      final ozDisplay = UnitConverter.formatAmount(storedMl, true);
      // Both display different strings but neither modifies the original
      expect(mlDisplay, equals('350 ml'));
      expect(ozDisplay, isNot(equals('350 ml')));
      // The oz value back-converted should equal the original
      final ozValue = UnitConverter.mlToOz(storedMl.toDouble());
      final backMl = UnitConverter.ozToMl(ozValue).round();
      expect(backMl, equals(storedMl));
    });
  });
}
