import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  AppTextField
//
//  Reusable text input built on top of TextFormField.
//  Supports: label, hint, prefix icon, suffix, validation,
//            multiline, counter, and read-only tap mode.
//
//  Usage:
//    AppTextField(label: 'Title', hint: 'Enter title', controller: _ctrl)
//    AppTextField(label: 'Description', maxLines: 4, controller: _ctrl)
//    AppTextField(label: 'Location', readOnly: true, onTap: () {})
// ─────────────────────────────────────────────────────────────────────────────

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.onChanged,
    this.onTap,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType        = TextInputType.text,
    this.textCapitalization  = TextCapitalization.sentences,
    this.maxLines            = 1,
    this.maxLength,
    this.readOnly            = false,
    this.enabled             = true,
    this.autofocus           = false,
    this.inputFormatters,
    this.focusNode,
  });

  final String                       label;
  final String?                      hint;
  final TextEditingController?       controller;
  final String? Function(String?)?   validator;
  final ValueChanged<String>?        onChanged;
  final VoidCallback?                onTap;
  final IconData?                    prefixIcon;
  final Widget?                      suffixIcon;
  final TextInputType                keyboardType;
  final TextCapitalization           textCapitalization;
  final int                          maxLines;
  final int?                         maxLength;
  final bool                         readOnly;
  final bool                         enabled;
  final bool                         autofocus;
  final List<TextInputFormatter>?    inputFormatters;
  final FocusNode?                   focusNode;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late FocusNode _focusNode;
  bool           _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() => _isFocused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    // Only dispose if we created the node ourselves
    if (widget.focusNode == null) {
      _focusNode.removeListener(_onFocusChange);
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color activeColor = isDark ? AppColors.primaryLight : AppColors.primary;
    final Color labelColor  = _isFocused
        ? activeColor
        : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize:       MainAxisSize.min,
      children: [
        // ── Label ────────────────────────────────────────────────────────────
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 180),
          style: TextStyle(
            fontSize:   12,
            fontWeight: FontWeight.w600,
            color:      labelColor,
            letterSpacing: 0.3,
          ),
          child: Text(widget.label),
        ),

        const SizedBox(height: 6),

        // ── Input field ───────────────────────────────────────────────────────
        TextFormField(
          controller:         widget.controller,
          focusNode:          _focusNode,
          validator:          widget.validator,
          onChanged:          widget.onChanged,
          onTap:              widget.onTap,
          keyboardType:       widget.keyboardType,
          textCapitalization: widget.textCapitalization,
          maxLines:           widget.maxLines,
          maxLength:          widget.maxLength,
          readOnly:           widget.readOnly,
          enabled:            widget.enabled,
          autofocus:          widget.autofocus,
          inputFormatters:    widget.inputFormatters,
          style: TextStyle(
            fontSize:   14,
            fontWeight: FontWeight.w500,
            color:      isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText:    widget.hint,
            counterText: '',     // Hide default counter; we show our own if needed
            prefixIcon: widget.prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(
                      widget.prefixIcon,
                      size:  18,
                      color: _isFocused
                          ? activeColor
                          : (isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiary),
                    ),
                  )
                : null,
            prefixIconConstraints: widget.prefixIcon != null
                ? const BoxConstraints(minWidth: 44)
                : null,
            suffixIcon: widget.suffixIcon ??
                (widget.readOnly
                    ? Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size:  20,
                          color: isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiary,
                        ),
                      )
                    : null),
          ),
        ),
      ],
    );
  }
}