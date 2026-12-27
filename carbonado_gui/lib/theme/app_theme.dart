import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Dark theme
// ---------------------------------------------------------------------------

class AppTheme {
  static const Color _accent = Color(0xFF7AB8E0);
  static const Color _onAccent = Color(0xFF0B1B26);
  static const Color _accentContainer = Color(0xFF1D3242);
  static const Color _onAccentContainer = Color(0xFFCDE5F4);
  static const Color _surfaceLowest = Color(0xFF121212);
  static const Color _surfaceLow = Color(0xFF181818);
  static const Color _surface = Color(0xFF1F1F1F);
  static const Color _surfaceHigh = Color(0xFF282828);
  static const Color _surfaceHighest = Color(0xFF313131);
  static const Color _text = Color(0xFFDCDDDE);
  static const Color _textMuted = Color(0xFF9B9B9B);
  static const Color _outline = Color(0xFF555555);
  static const Color _outlineVariant = Color(0xFF333333);
  static const Color _error = Color(0xFFE57373);
  static const Color _onError = Color(0xFF1A0E0E);

  static const double _cardRadius = 10;
  static const double _dialogRadius = 16;
  static const double _dialogTitleFontSize = 17;
  static const double _tooltipRadius = 6;
  static const double _tooltipFontSize = 12;

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    colorScheme: _colorScheme,
    scaffoldBackgroundColor: _surfaceLow,
    visualDensity: VisualDensity.compact,
    dividerColor: _outlineVariant,
    cardTheme: CardThemeData(
      elevation: 4,
      margin: EdgeInsets.zero,
      color: _surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_cardRadius)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _surfaceHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_dialogRadius)),
      titleTextStyle: const TextStyle(fontSize: _dialogTitleFontSize, fontWeight: FontWeight.w600, color: _text),
    ),
    listTileTheme: const ListTileThemeData(dense: true, iconColor: _text, textColor: _text),
    sliderTheme: const SliderThemeData(
      inactiveTrackColor: _outlineVariant,
      trackHeight: 4,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6, elevation: 2),
      overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: _surfaceHighest,
        borderRadius: BorderRadius.circular(_tooltipRadius),
        border: Border.all(color: _outline),
      ),
      textStyle: const TextStyle(fontSize: _tooltipFontSize, color: _text),
    ),
    scrollbarTheme: const ScrollbarThemeData(thumbVisibility: WidgetStatePropertyAll(true)),
  );

  static ColorScheme get _colorScheme => ColorScheme.fromSeed(seedColor: _accent, brightness: Brightness.dark).copyWith(
    primary: _accent,
    onPrimary: _onAccent,
    primaryContainer: _accentContainer,
    onPrimaryContainer: _onAccentContainer,
    surface: _surface,
    onSurface: _text,
    onSurfaceVariant: _textMuted,
    surfaceContainerLowest: _surfaceLowest,
    surfaceContainerLow: _surfaceLow,
    surfaceContainer: _surface,
    surfaceContainerHigh: _surfaceHigh,
    surfaceContainerHighest: _surfaceHighest,
    outline: _outline,
    outlineVariant: _outlineVariant,
    error: _error,
    onError: _onError,
  );
}
