import 'package:collabo/core/constants/app_spacing.dart';
import 'package:collabo/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One-time code input shown as separate boxes. A single invisible text field
/// sits on top, so paste and SMS autofill work.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    this.length = 6,
    this.controller,
    this.onChanged,
    this.onCompleted,
    this.hasError = false,
    this.autofocus = true,
    this.enabled = true,
  });

  final int length;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// Called when all digits are entered.
  final ValueChanged<String>? onCompleted;
  final bool hasError;
  final bool autofocus;
  final bool enabled;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  late final TextEditingController _controller;
  late final bool _ownsController;
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    _focus.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onChanged(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) {
      widget.onCompleted?.call(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Verification code',
      textField: true,
      child: SizedBox(
        height: 56,
        child: Stack(
          children: <Widget>[
            ListenableBuilder(
              listenable: Listenable.merge(<Listenable>[_controller, _focus]),
              builder: (context, _) => _buildBoxes(context),
            ),
            Positioned.fill(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                enabled: widget.enabled,
                expands: true,
                maxLines: null,
                showCursor: false,
                enableInteractiveSelection: false,
                keyboardType: TextInputType.number,
                autofillHints: const <String>[AutofillHints.oneTimeCode],
                style: const TextStyle(color: Colors.transparent),
                cursorColor: Colors.transparent,
                decoration: const InputDecoration.collapsed(hintText: ''),
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                onChanged: _onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoxes(BuildContext context) {
    final colors = context.colors;
    final text = _controller.text;
    final activeIndex = text.length < widget.length
        ? text.length
        : widget.length - 1;

    return Row(
      children: <Widget>[
        for (var i = 0; i < widget.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: widget.hasError
                      ? colors.error
                      : (_focus.hasFocus && i == activeIndex)
                          ? colors.primary
                          : colors.outline,
                  width: (_focus.hasFocus && i == activeIndex) ? 1.5 : 1,
                ),
              ),
              child: Text(
                i < text.length ? text[i] : '',
                style: context.text.titleLarge,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
