import 'dart:math' as math;

import 'package:an_nuur_quran/core/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double ratio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

void main() {
  test('§9: afarta midab ee rasmiga ah', () {
    expect(AppColors.mist, const Color(0xFFE4EEEA));
    expect(AppColors.mint, const Color(0xFFA9CDB8));
    expect(AppColors.jade, const Color(0xFF3E8E7E));
    expect(AppColors.deep, const Color(0xFF123B36));
  });

  test('Qoraalku waa cad yahay (WCAG AA 4.5:1)', () {
    for (final (name, fg, bg) in [
      ('qoraal/asal', AppColors.deep, AppColors.mist),
      ('labaad/asal', AppColors.muted, AppColors.mist),
      ('labaad/kaar', AppColors.muted, AppColors.paper),
      ('labaad/goob', AppColors.muted, AppColors.mintTint),
      ('badhan dansan', AppColors.muted, AppColors.line),
      ('cagaar/asal', AppColors.jadeInk, AppColors.mist),
      ('cagaar/kaar', AppColors.jadeInk, AppColors.paper),
      ('badhan', Colors.white, AppColors.jadeInk),
      ('madow/mint', AppColors.deep, AppColors.mint),
      ('madow/mintTint', AppColors.deep, AppColors.mintTint),
      ('mint/madow', AppColors.mint, AppColors.deep),
      ('mintSoft/madow', AppColors.mintSoft, AppColors.deep),
      ('khalad/asal', AppColors.error, AppColors.mist),
    ]) {
      expect(ratio(fg, bg), greaterThanOrEqualTo(4.5), reason: name);
    }
  });
}
