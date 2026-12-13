import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

/// A one-time code, drawn as boxes over a single real text field, so paste,
/// SMS autofill and screen readers all work as they would on any field.
class WmCodeInput extends StatefulWidget {
  const WmCodeInput({
    super.key,
    required this.controller,
    this.label = 'Verification code',
    this.length = 6,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
  });

  final TextEditingController controller;
  final String label;
  final int length;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  /// Called when the last digit goes in.
  final ValueChanged<String>? onCompleted;

  @override
  State<WmCodeInput> createState() => _WmCodeInputState();
}

class _WmCodeInputState extends State<WmCodeInput> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final error = widget.errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: WmType.caption.copyWith(color: c.textSecondary),
          ),
        ),
        const SizedBox(height: WmSpace.sm),
        Stack(
          children: [
            ExcludeSemantics(
              child: ListenableBuilder(
                listenable: Listenable.merge([widget.controller, _focus]),
                builder: (context, _) => _buildBoxes(c),
              ),
            ),
            Positioned.fill(
              child: Semantics(
                label: '${widget.label}, ${widget.length} digits',
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  showCursor: false,
                  style: WmType.title.copyWith(color: Colors.transparent),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: WmSpace.lg),
                  ),
                  onChanged: (code) {
                    widget.onChanged?.call(code);
                    if (code.length == widget.length) {
                      widget.onCompleted?.call(code);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: WmSpace.sm),
          Semantics(
            liveRegion: true,
            child: Text(error, style: WmType.caption.copyWith(color: c.error)),
          ),
        ],
      ],
    );
  }

  Widget _buildBoxes(WmColors c) {
    final code = widget.controller.text;
    final active = code.length.clamp(0, widget.length - 1);

    return Row(
      children: [
        for (var i = 0; i < widget.length; i++) ...[
          if (i > 0) const SizedBox(width: WmSpace.sm),
          Expanded(
            child: _CodeBox(
              digit: i < code.length ? code[i] : '',
              focused: widget.enabled && _focus.hasFocus && i == active,
              hasError: widget.errorText != null,
              enabled: widget.enabled,
            ),
          ),
        ],
      ],
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({
    required this.digit,
    required this.focused,
    required this.hasError,
    required this.enabled,
  });

  final String digit;
  final bool focused;
  final bool hasError;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final border = focused
        ? c.primary
        : hasError
        ? c.error
        : c.outline;

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enabled ? c.surface : c.disabled,
        borderRadius: WmRadius.input,
        border: Border.all(color: border, width: focused ? 2 : 1),
      ),
      child: Text(
        digit,
        style: WmType.title.copyWith(
          color: enabled ? c.textPrimary : c.onDisabled,
        ),
      ),
    );
  }
}
