import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/strings.dart';

/// Lambar gacanta lagu qoro oo u dhexeeya [min] iyo [max]. `null` = laga noqday.
Future<int?> showNumberDialog(
  BuildContext context, {
  required String title,
  required int min,
  required int max,
  int? initial,
}) =>
    showDialog<int>(
      context: context,
      builder: (_) => _NumberDialog(title: title, min: min, max: max, initial: initial),
    );

class _NumberDialog extends StatefulWidget {
  const _NumberDialog({required this.title, required this.min, required this.max, this.initial});

  final String title;
  final int min;
  final int max;
  final int? initial;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final _text = TextEditingController(text: widget.initial?.toString() ?? '');
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final n = int.tryParse(_text.text);
    if (n == null || n < widget.min || n > widget.max) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(n);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: TextField(
          controller: _text,
          autofocus: true,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
          onChanged: (_) => _invalid ? setState(() => _invalid = false) : null,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            helperText: S.numberBetween(widget.min, widget.max),
            helperMaxLines: 2,
            errorText: _invalid ? S.numberBetween(widget.min, widget.max) : null,
            errorMaxLines: 2,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(S.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(112, 48)),
            onPressed: _submit,
            child: const Text(S.ok),
          ),
        ],
      );
}
