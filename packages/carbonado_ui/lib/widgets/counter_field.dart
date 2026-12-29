import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Counter field
// ---------------------------------------------------------------------------

class CounterField extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const CounterField({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.8)),
        color: cs.surfaceContainerHigh,
      ),
      child: Row(
        children: [
          _stepButton(context, icon: Icons.remove, target: _min, sign: -1),
          Expanded(
            child: Center(
              child: Text(
                '$value',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ),
          ),
          _stepButton(context, icon: Icons.add, target: _max, sign: 1),
        ],
      ),
    );
  }

  Widget _stepButton(BuildContext context, {required IconData icon, required int target, required int sign}) {
    final distance = (target - value).abs();
    final step = _adaptiveStep(distance);
    final ctrlStep = _fastAdaptiveStep(distance);
    final signText = sign < 0 ? '-' : '+';

    return _StepButton(
      icon: icon,
      enabled: value != target,
      tooltip: AppLocalizations.of(context)!.counter_steps('${signText}1', '$signText$step', '$signText$ctrlStep'),
      onPrimaryTap: () => _setValue(value + sign),
      onSecondaryTap: () => _setValue(value + sign * step),
      onCtrlSecondaryTap: () => _setValue(value + sign * ctrlStep),
    );
  }

  int get _min => math.min(min, max);

  int get _max => math.max(min, max);

  void _setValue(int next) {
    final clamped = next.clamp(_min, _max);
    if (clamped != value) onChanged(clamped);
  }

  int _adaptiveStep(int distance) {
    if (distance <= 10) return 1;
    if (distance <= 20) return 2;

    return _niceStep((distance / 10).ceil());
  }

  int _fastAdaptiveStep(int distance) {
    if (distance <= 1) return 1;
    if (distance <= 10) return 2;
    if (distance <= 20) return 5;
    if (distance <= 50) return 10;

    return _niceStep((distance / 4).ceil());
  }

  int _niceStep(int step) {
    final exponent = math.pow(10, '$step'.length - 1).toInt();
    final normalized = step / exponent;

    if (normalized <= 1) return exponent;
    if (normalized <= 2) return 2 * exponent;
    if (normalized <= 5) return 5 * exponent;
    return 10 * exponent;
  }
}

// ---------------------------------------------------------------------------
// Step button
// ---------------------------------------------------------------------------

class _StepButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final String tooltip;
  final VoidCallback onPrimaryTap;
  final VoidCallback onSecondaryTap;
  final VoidCallback onCtrlSecondaryTap;

  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.tooltip,
    required this.onPrimaryTap,
    required this.onSecondaryTap,
    required this.onCtrlSecondaryTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: tooltip,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: enabled ? onPrimaryTap : null,
          onSecondaryTap: enabled ? _onSecondaryTap : null,
          child: SizedBox(
            width: 28,
            height: double.infinity,
            child: Center(
              child: Icon(
                icon,
                size: 16,
                color: enabled ? theme.colorScheme.primary : theme.disabledColor.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onSecondaryTap() => HardwareKeyboard.instance.isControlPressed ? onCtrlSecondaryTap() : onSecondaryTap();
}
