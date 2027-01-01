import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/lesson.dart';
import 'number_dialog.dart';

/// Tirada ku celcelinta 1–100: badhamo, jiidis, ama lambar gacanta lagu qoro.
class RepeatCard extends StatelessWidget {
  const RepeatCard({
    super.key,
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String hint;
  final int value;
  final ValueChanged<int> onChanged;

  Future<void> _type(BuildContext context) async {
    final n = await showNumberDialog(context, title: title, min: minRepeat, max: maxRepeat, initial: value);
    if (n != null) onChanged(n);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium?.copyWith(fontSize: 18)),
          const SizedBox(height: 2),
          Text(hint, style: text.bodySmall?.copyWith(fontSize: 13.5, height: 1.35)),
          const SizedBox(height: 8),
          Row(
            children: [
              _StepButton(
                icon: Icons.remove_rounded,
                label: '${S.less}: $title',
                onStep: value > minRepeat ? () => onChanged(value - 1) : null,
              ),
              Expanded(
                child: Semantics(
                  button: true,
                  label: '$title: ${S.times(value)}',
                  hint: S.typeNumber,
                  excludeSemantics: true,
                  onTap: () => _type(context),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _type(context),
                    child: Text(
                      '$value',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 46,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
              _StepButton(
                icon: Icons.add_rounded,
                label: '${S.more}: $title',
                onStep: value < maxRepeat ? () => onChanged(value + 1) : null,
              ),
            ],
          ),
          Row(
            children: [
              ExcludeSemantics(child: Text('$minRepeat', style: text.bodySmall)),
              Expanded(
                child: Slider(
                  value: value.toDouble(),
                  min: minRepeat.toDouble(),
                  max: maxRepeat.toDouble(),
                  semanticFormatterCallback: (v) => S.times(v.round()),
                  onChanged: (v) {
                    if (v.round() != value) onChanged(v.round());
                  },
                ),
              ),
              ExcludeSemantics(child: Text('$maxRepeat', style: text.bodySmall)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Taabo = hal. Haay = si degdeg ah u soco.
class _StepButton extends StatefulWidget {
  const _StepButton({required this.icon, required this.label, required this.onStep});

  final IconData icon;
  final String label;
  final VoidCallback? onStep;

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  Timer? _timer;

  void _step() {
    final step = widget.onStep;
    if (step == null) return _stop();
    HapticFeedback.selectionClick();
    step();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onStep != null;
    return Semantics(
      button: true,
      enabled: on,
      label: widget.label,
      excludeSemantics: true,
      onTap: on ? _step : null,
      child: GestureDetector(
        onLongPressStart: (_) => _timer = Timer.periodic(const Duration(milliseconds: 70), (_) => _step()),
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        child: Material(
          color: on ? AppColors.mintTint : AppColors.mist,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: on ? _step : null,
            child: SizedBox.square(
              dimension: 56,
              child: Icon(widget.icon, size: 28, color: on ? AppColors.deep : AppColors.muted.withValues(alpha: .5)),
            ),
          ),
        ),
      ),
    );
  }
}
