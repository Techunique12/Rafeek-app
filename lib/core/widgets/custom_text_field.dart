import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:rafeek_app/core/widgets/custom_validator_widget.dart';
import 'package:rafeek_app/util/dimensions.dart';

class CustomTextField extends StatefulWidget {
  final String? label;
  final String? hint;

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;

  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  final bool obscureText;
  final bool enabled;
  final bool autofocus;
  final bool readOnly;

  final int maxLines;
  final int? maxLength;

  final TextCapitalization textCapitalization;

  final IconData? prefixIcon;
  final Widget? prefixWidget;
  final Widget? suffixWidget;

  final Color? prefixIconColor;
  final Color? suffixIconColor;

  final double? fontSize;
  final double? labelFontSize;
  final double? hintFontSize;

  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;

  final double borderRadius;

  final EdgeInsetsGeometry? contentPadding;

  final String? Function(String?)? validator;
  final String? Function()? externalValidator;

  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onTap;

  final List<TextInputFormatter>? inputFormatters;

  final bool showBorder;
  final bool required;
  final bool showError;

  const CustomTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.focusNode,
    this.nextFocus,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.prefixIcon,
    this.prefixWidget,
    this.suffixWidget,
    this.prefixIconColor,
    this.suffixIconColor,
    this.fontSize,
    this.labelFontSize,
    this.hintFontSize,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderRadius = Dimensions.radiusLarge,
    this.contentPadding,
    this.validator,
    this.externalValidator,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.inputFormatters,
    this.showBorder = true,
    this.required = false,
    this.showError = true,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;

  String? _errorText;

  bool _hasAttemptedValidation = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant CustomTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.obscureText != widget.obscureText) {
      _obscureText = widget.obscureText;
    }

    if (oldWidget.validator != widget.validator ||
        oldWidget.externalValidator != widget.externalValidator) {
      _errorText = null;
      _hasAttemptedValidation = false;
    }
  }

  String? _runValidator(String? value) {
    _hasAttemptedValidation = true;

    final error =
        widget.externalValidator?.call() ?? widget.validator?.call(value);

    if (_errorText != error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _errorText == error) return;

        setState(() {
          _errorText = error;
        });
      });
    }

    return error;
  }

  void _validateOnChanged(String value) {
    if (!_hasAttemptedValidation) return;

    final error =
        widget.externalValidator?.call() ?? widget.validator?.call(value);

    if (_errorText != error) {
      setState(() {
        _errorText = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final normalBorderColor =
        widget.borderColor ?? theme.disabledColor.withValues(alpha: 0.5);

    final focusedBorderColor = widget.focusedBorderColor ?? theme.primaryColor;

    final errorBorderColor = widget.errorBorderColor ?? theme.colorScheme.error;

    final hasError = _errorText != null && _errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: widget.label,
                  style: TextStyle(
                    fontSize:
                        widget.labelFontSize ?? Dimensions.fontSizeDefault.sp,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
                if (widget.required)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: theme.colorScheme.error,
                      fontSize:
                          widget.labelFontSize ?? Dimensions.fontSizeDefault.sp,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 6.h),
        ],

        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          obscureText: _obscureText,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          readOnly: widget.readOnly,
          minLines: 1,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          maxLength: widget.maxLength,
          textCapitalization: widget.textCapitalization,
          validator: _runValidator,
          autovalidateMode: AutovalidateMode.disabled,
          inputFormatters: widget.inputFormatters,
          style: TextStyle(
            fontSize: widget.fontSize ?? Dimensions.fontSizeDefault.sp,
            color: theme.textTheme.bodyLarge?.color,
          ),
          cursorColor: theme.primaryColor,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(
              fontSize: widget.hintFontSize ?? Dimensions.fontSizeDefault.sp,
              color: theme.disabledColor,
            ),
            filled: true,
            fillColor:
                widget.fillColor ??
                theme.inputDecorationTheme.fillColor ??
                theme.cardColor,
            isDense: true,
            contentPadding:
                widget.contentPadding ??
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            prefixIcon: _buildPrefixIcon(theme),
            suffixIcon: _buildSuffixIcon(theme),
            border: _buildBorder(normalBorderColor),
            enabledBorder: _buildBorder(
              hasError ? errorBorderColor : normalBorderColor,
            ),
            focusedBorder: _buildBorder(
              hasError ? errorBorderColor : focusedBorderColor,
            ),
            errorBorder: _buildBorder(errorBorderColor),
            focusedErrorBorder: _buildBorder(errorBorderColor),
            errorStyle: const TextStyle(fontSize: 0, height: 0),
          ),
          onTap: widget.onTap,
          onChanged: (value) {
            if (widget.controller != null) {
              widget.controller!.value = widget.controller!.value.copyWith(
                composing: TextRange.empty,
              );
            }

            _validateOnChanged(value);
            widget.onChanged?.call(value);
          },
          onEditingComplete: widget.onEditingComplete,
          onFieldSubmitted: (value) {
            if (widget.nextFocus != null) {
              FocusScope.of(context).requestFocus(widget.nextFocus!);
            } else {
              widget.onSubmitted?.call(value);
            }
          },
          onTapOutside: (_) {
            FocusScope.of(context).unfocus();
          },
        ),

        if (widget.showError && hasError)
          CustomValidatorWidget(message: _errorText!),
      ],
    );
  }

  Widget? _buildPrefixIcon(ThemeData theme) {
    if (widget.prefixWidget != null) {
      return widget.prefixWidget;
    }

    if (widget.prefixIcon != null) {
      return Icon(
        widget.prefixIcon,
        size: Dimensions.iconSizeDefault.sp,
        color:
            widget.prefixIconColor ??
            theme.disabledColor.withValues(alpha: 0.5),
      );
    }

    return null;
  }

  Widget? _buildSuffixIcon(ThemeData theme) {
    if (widget.obscureText) {
      return IconButton(
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
        icon: Icon(
          _obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          color:
              widget.suffixIconColor ??
              theme.disabledColor.withValues(alpha: 0.5),
        ),
      );
    }

    return widget.suffixWidget;
  }

  OutlineInputBorder _buildBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      borderSide: BorderSide(
        color: color,
        width: widget.showBorder ? 1 : 0,
        style: widget.showBorder ? BorderStyle.solid : BorderStyle.none,
      ),
    );
  }
}
