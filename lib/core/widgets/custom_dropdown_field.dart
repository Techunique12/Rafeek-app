import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:rafeek_app/core/widgets/custom_validator_widget.dart';
import 'package:rafeek_app/util/dimensions.dart';

class CustomDropdownFormField<T> extends StatefulWidget {
  const CustomDropdownFormField({
    super.key,
    required this.items,
    required this.onChanged,
    this.hint,
    this.label,
    this.validator,
    this.enabled = true,
    this.initialValue,
    this.required = false,
    this.onTap,
    this.icon,
  });

  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  final String? hint;
  final String? label;
  final String? Function(T?)? validator;

  final bool enabled;
  final T? initialValue;
  final bool required;

  /// Custom tap action.
  /// Receives FormField's didChange callback.
  final void Function(ValueChanged<T?> didChange)? onTap;

  final IconData? icon;

  @override
  State<CustomDropdownFormField<T>> createState() =>
      _CustomDropdownFormFieldState<T>();
}

class _CustomDropdownFormFieldState<T>
    extends State<CustomDropdownFormField<T>> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          _buildLabel(theme),
          SizedBox(height: 8.h),
        ],
        _buildFormField(theme),
      ],
    );
  }

  Widget _buildLabel(ThemeData theme) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: widget.label,
            style: TextStyle(fontSize: Dimensions.fontSizeDefault.sp),
          ),
          if (widget.required)
            TextSpan(
              text: ' *',
              style: TextStyle(
                color: theme.colorScheme.error,
                fontSize: Dimensions.fontSizeDefault.sp,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFormField(ThemeData theme) {
    return FormField<T>(
      initialValue: widget.initialValue,
      validator: widget.validator,
      enabled: widget.enabled,
      builder: (field) {
        final hasError = field.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.onTap != null)
              _buildCustomTapField(
                theme: theme,
                value: field.value,
                hasError: hasError,
                onTap: () => widget.onTap!(field.didChange),
              )
            else
              _buildDropdownField(field: field, theme: theme),
            _buildErrorMessage(field),
          ],
        );
      },
    );
  }

  Widget _buildDropdownField({
    required FormFieldState<T> field,
    required ThemeData theme,
  }) {
    final selectedValue = widget.items.any((item) => item.value == field.value)
        ? field.value
        : null;

    return DropdownButtonFormField<T>(
      key: ValueKey(selectedValue),
      initialValue: selectedValue,
      hint: widget.hint != null
          ? Text(
              widget.hint!,
              style: TextStyle(fontSize: Dimensions.fontSizeDefault.sp),
            )
          : null,
      items: widget.items,
      onChanged: widget.enabled
          ? (value) {
              field.didChange(value);
              widget.onChanged?.call(value);
            }
          : null,
      decoration: _inputDecoration(theme: theme, hasError: field.hasError),
    );
  }

  Widget _buildCustomTapField({
    required ThemeData theme,
    required T? value,
    required bool hasError,
    required VoidCallback onTap,
  }) {
    final selectedItem = _getSelectedItem(value);

    return InkWell(
      onTap: widget.enabled ? onTap : null,
      borderRadius: BorderRadius.circular(Dimensions.radiusMedium.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: widget.enabled
              ? theme.inputDecorationTheme.fillColor
              : theme.disabledColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(Dimensions.radiusMedium.r),
          border: Border.all(
            color: hasError ? theme.colorScheme.error : Colors.grey,
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            if (widget.icon != null) ...[
              Icon(
                widget.icon,
                size: 22.sp,
                color: widget.enabled ? Colors.grey : Colors.grey.shade400,
              ),
              SizedBox(width: 10.w),
            ],
            Expanded(
              child: selectedItem != null
                  ? selectedItem.child
                  : Text(
                      widget.hint ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: Dimensions.fontSizeDefault.sp,
                        color: Colors.grey,
                      ),
                    ),
            ),
            SizedBox(width: 8.w),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: widget.enabled ? Colors.grey : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorMessage(FormFieldState<T> field) {
    if (!field.hasError || field.errorText == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: CustomValidatorWidget(message: field.errorText!),
    );
  }

  InputDecoration _inputDecoration({
    required ThemeData theme,
    required bool hasError,
  }) {
    final borderColor = hasError ? theme.colorScheme.error : Colors.grey;

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusMedium.r),
      borderSide: BorderSide(color: borderColor, width: 0.5),
    );

    return InputDecoration(
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
      errorStyle: const TextStyle(height: 0, fontSize: 0),
      prefixIcon: widget.icon != null
          ? Icon(widget.icon, color: Colors.grey)
          : null,
      enabledBorder: border,
      focusedBorder: border,
      border: border,
      errorBorder: border,
      focusedErrorBorder: border,
    );
  }

  DropdownMenuItem<T>? _getSelectedItem(T? value) {
    if (value == null) return null;

    for (final item in widget.items) {
      if (item.value == value) {
        return item;
      }
    }

    return null;
  }
}
