import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'edges.dart';
import 'inline_message.dart';
import 'palette.dart';
import 'text_styles.dart';

/// An input field with its label above, a sunken edge and a line for an error.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.errorText,
    this.data = false,
    this.readOnly = false,
    this.autofocus = false,
    this.obscure = false,
    this.inputFormatters,
    this.minLines,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Shown below the field; null shows nothing.
  final String? errorText;

  /// Fixed width font for host names, numbers and PEM text.
  final bool data;

  final bool readOnly;
  final bool autofocus;

  /// For passwords.
  final bool obscure;

  final List<TextInputFormatter>? inputFormatters;
  final int? minLines;

  /// Null lets the field grow with its content.
  final int? maxLines;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      // Room for the focus ring.
      spacing: FocusRing.reach,
      children: [
        ExcludeSemantics(child: Text(widget.label)),
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) => setState(() => _focused = focused),
          child: FocusRing(
            visible: _focused,
            child: Bevel(
              edge: AppEdge.sunken,
              color: Palette.paper,
              child: Semantics(
                label: widget.label,
                child: TextField(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  readOnly: widget.readOnly,
                  autofocus: widget.autofocus,
                  obscureText: widget.obscure,
                  inputFormatters: widget.inputFormatters,
                  minLines: widget.minLines,
                  maxLines: widget.maxLines,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  // Keeps the focus, to correct what was entered.
                  onEditingComplete: widget.onSubmitted == null ? null : () {},
                  style: (widget.data ? text.data : text.body).copyWith(
                    color: Palette.ink,
                  ),
                  cursorOpacityAnimates: false,
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.all(8),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.errorText case final error?) InlineMessage.error(error),
      ],
    );
  }
}
