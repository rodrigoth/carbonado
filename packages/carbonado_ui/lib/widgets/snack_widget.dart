import 'package:carbonado_ui/theme/status_colors.dart';
import 'package:material_ui/material_ui.dart';

class SnackWidget {
  static const double _width = 640;
  static const double _radius = 10;
  static const double _iconSize = 18;
  static const double _iconGap = 10;
  static const Duration _minDuration = Duration(seconds: 3);
  static const Duration _maxDuration = Duration(seconds: 15);
  static const int _readingMsPerCharacter = 60;

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    bool isWarning = false,
    Duration? duration,
  }) {
    final color = isError
        ? StatusColors.negative
        : isWarning
        ? StatusColors.warning
        : StatusColors.positive;
    final icon = isError
        ? Icons.error_outline
        : isWarning
        ? Icons.warning_amber_rounded
        : Icons.check_circle_outline;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, size: _iconSize, color: StatusColors.onStatus),
              const SizedBox(width: _iconGap),
              Expanded(
                child: Text(message, style: const TextStyle(color: StatusColors.onStatus)),
              ),
            ],
          ),
          backgroundColor: color,
          duration: duration ?? _readingTime(message),
          behavior: SnackBarBehavior.floating,
          width: _width,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
        ),
      );
  }

  static Duration _readingTime(String message) {
    final reading = Duration(milliseconds: message.length * _readingMsPerCharacter);
    if (reading < _minDuration) return _minDuration;
    return reading > _maxDuration ? _maxDuration : reading;
  }
}
