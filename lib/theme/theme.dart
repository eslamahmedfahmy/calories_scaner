import 'package:material_ui/material_ui.dart';

import 'color_schemes.dart';

ThemeData _buildTheme(
  ColorScheme colorScheme,
  AppColorsExtension customColors,
) {
  return ThemeData(
    useMaterial3: true,
    primaryColor: colorScheme.primary,
    colorScheme: colorScheme,

    extensions: [customColors],
    scaffoldBackgroundColor: colorScheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      centerTitle: true,
    ),
  );
}

ThemeData buildLightTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xfff9f6f1),
    brightness: Brightness.light,
  );
  return _buildTheme(colorScheme, AppPalettes.light);
}
