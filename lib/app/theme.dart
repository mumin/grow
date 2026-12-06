import 'package:material_ui/material_ui.dart';

/// App-wide visual design. Widgets read colors and text styles from
/// `Theme.of(context)`; they never hard-code them.
abstract final class AppTheme {
  /// The brand color every other color in the scheme is derived from.
  static const Color seed = Color(0xFF3B7D4F);

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
      ),
    );
  }
}
