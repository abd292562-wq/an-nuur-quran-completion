import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_motion.dart';

/// Isla qaabka An-Nuur Online: Figtree + Amiri, geeso jilicsan, hadh khafiif ah.
abstract final class AppTheme {
  static const double radius = 16;
  static const double cardRadius = 22;
  static const double panelRadius = 28;

  /// Ballaca ugu badan ee nuxurka (tablet).
  static const double maxWidth = 600;

  static const String fontFamily = 'Figtree';
  static const String arabicFontFamily = 'Amiri';

  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x12123B36), blurRadius: 24, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x0A123B36), blurRadius: 4, offset: Offset(0, 1)),
  ];

  static TextStyle arabic({
    double size = 24,
    Color color = AppColors.deep,
    FontWeight weight = FontWeight.w700,
    double height = 1.5,
  }) =>
      TextStyle(
        fontFamily: arabicFontFamily,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color,
        letterSpacing: 0,
      );

  static const _button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    letterSpacing: -.1,
  );

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.jadeInk,
      onPrimary: Colors.white,
      primaryContainer: AppColors.mintTint,
      onPrimaryContainer: AppColors.deep,
      secondary: AppColors.deep,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.mintTint,
      onSecondaryContainer: AppColors.deep,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: AppColors.errorTint,
      onErrorContainer: AppColors.error,
      surface: AppColors.paper,
      onSurface: AppColors.deep,
      onSurfaceVariant: AppColors.muted,
      surfaceTint: Colors.transparent,
      outline: AppColors.jade,
      outlineVariant: AppColors.line,
      inverseSurface: AppColors.deep,
      onInverseSurface: AppColors.mist,
      inversePrimary: AppColors.mint,
      shadow: AppColors.deep,
      scrim: Color(0xFF06201D),
    );

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: fontFamily);
    final t = base.textTheme.apply(bodyColor: AppColors.deep, displayColor: AppColors.deep);
    final text = t.copyWith(
      headlineMedium: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.8, height: 1.15),
      headlineSmall: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.6, height: 1.2),
      titleLarge: t.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.4, height: 1.25),
      titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.2, fontSize: 17),
      bodyLarge: t.bodyLarge?.copyWith(letterSpacing: 0),
      bodyMedium: t.bodyMedium?.copyWith(height: 1.45, letterSpacing: 0, fontSize: 14.5),
      bodySmall: t.bodySmall?.copyWith(letterSpacing: 0, fontSize: 13, color: AppColors.muted),
      labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0),
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.mist,
      canvasColor: AppColors.paper,
      splashFactory: InkSparkle.splashFactory,
      textTheme: text,
      primaryTextTheme: text,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
          // iOS: dib-u-jiidista gacanta (swipe back) waa in ay shaqaysaa.
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      iconTheme: const IconThemeData(color: AppColors.deep),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.mist,
        foregroundColor: AppColors.deep,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontSize: 21, letterSpacing: -.5, fontWeight: FontWeight.w800),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.jadeInk,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.line,
          disabledForegroundColor: AppColors.muted,
          minimumSize: const Size.fromHeight(56),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: shape,
          textStyle: _button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deep,
          minimumSize: const Size.fromHeight(56),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: const BorderSide(color: AppColors.jade, width: 1.4),
          shape: shape,
          textStyle: _button.copyWith(fontSize: 15.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.jadeInk,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: _button.copyWith(fontSize: 14.5),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.jade,
        inactiveTrackColor: AppColors.line,
        thumbColor: AppColors.deep,
        overlayColor: Color(0x1F3E8E7E),
        trackHeight: 6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.paper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: AppColors.muted),
        border: _border(AppColors.line),
        enabledBorder: _border(AppColors.line),
        focusedBorder: _border(AppColors.jade, 1.8),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error, 1.8),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(panelRadius)),
        titleTextStyle: text.titleLarge?.copyWith(fontSize: 20),
        contentTextStyle: text.bodyMedium?.copyWith(fontSize: 15),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: AppColors.line,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(panelRadius)),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    );
  }

  static OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: c, width: w),
      );
}
