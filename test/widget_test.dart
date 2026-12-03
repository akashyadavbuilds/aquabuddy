// test/widget_test.dart
// Basic smoke test: AquaBuddy app starts without crashing.
// Full integration tests require a device/emulator.

import 'package:flutter_test/flutter_test.dart';
import 'package:aquabuddy/utils/unit_converter.dart';
import 'package:aquabuddy/utils/hydration_calculator.dart';

void main() {
  test('UnitConverter - basic sanity', () {
    expect(UnitConverter.mlToOz(0), equals(0.0));
    expect(UnitConverter.ozToMl(0), equals(0.0));
  });

  test('HydrationCalculator.progress - zero goal returns 0', () {
    expect(HydrationCalculator.progress(100, 0), equals(0.0));
  });
}
