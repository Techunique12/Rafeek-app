import 'package:country_picker/country_picker.dart';
import 'package:country_search/country_search.dart' as country_search;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

import 'package:rafeek_app/core/widgets/custom_sheet_handle.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/core/widgets/custom_validator_widget.dart';
import 'package:rafeek_app/util/dimensions.dart';

class CustomPhoneField extends StatefulWidget {
  final PhoneController? phoneController;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;

  final TextInputAction? textInputAction;
  final bool enabled;
  final bool autofocus;
  final bool readOnly;
  final bool showBorder;
  final bool required;

  final TextCapitalization textCapitalization;

  final Color? prefixIconColor;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;

  final double? fontSize;
  final double? labelFontSize;
  final double? hintFontSize;
  final double borderRadius;

  final EdgeInsetsGeometry? contentPadding;

  final void Function(PhoneNumber?)? onChanged;
  final void Function(PhoneNumber?)? onSubmitted;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onTap;

  final List<TextInputFormatter>? inputFormatters;
  final String initialCountryCode;

  final String? serverError;

  const CustomPhoneField({
    super.key,
    this.phoneController,
    this.focusNode,
    this.nextFocus,
    this.textInputAction = TextInputAction.next,
    this.enabled = true,
    this.autofocus = false,
    this.readOnly = false,
    this.showBorder = true,
    this.required = false,
    this.textCapitalization = TextCapitalization.none,
    this.prefixIconColor,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.fontSize,
    this.labelFontSize,
    this.hintFontSize,
    this.borderRadius = Dimensions.radiusLarge,
    this.contentPadding,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.inputFormatters,
    this.initialCountryCode = 'EG',
    this.serverError,
  });

  @override
  State<CustomPhoneField> createState() => _CustomPhoneFieldState();
}

class _CustomPhoneFieldState extends State<CustomPhoneField> {
  final TextEditingController _searchController = TextEditingController();

  final TextEditingController _phoneTextController = TextEditingController();

  final List<Country> _countries = CountryService().getAll();

  List<Country> _filteredCountries = [];

  late IsoCode _selectedCountry;

  PhoneNumber? _phoneNumber;

  String? _errorText;

  bool _hasAttemptedValidation = false;

  String get completeNumber {
    final phone = _phoneNumber;

    if (phone == null || phone.nsn.trim().isEmpty) {
      return '';
    }

    return phone.international;
  }

  PhoneNumber? get phoneNumber => _phoneNumber;

  String _countryName(BuildContext context, Country country) {
    return country_search.CountryLocalizations.of(
      context,
    ).getCountryName(country.countryCode);
  }

  IsoCode _parseCountry(String code) {
    return IsoCode.values.firstWhere(
      (country) => country.name.toUpperCase() == code.toUpperCase(),
      orElse: () => IsoCode.EG,
    );
  }

  @override
  void initState() {
    super.initState();

    _filteredCountries = List<Country>.from(_countries);

    _phoneNumber = widget.phoneController?.value;

    _selectedCountry =
        _phoneNumber?.isoCode ?? _parseCountry(widget.initialCountryCode);

    _phoneTextController.text = _phoneNumber?.nsn ?? '';
  }

  @override
  void dispose() {
    _searchController.dispose();
    _phoneTextController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant CustomPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.phoneController != widget.phoneController) {
      _phoneNumber = widget.phoneController?.value;

      _selectedCountry =
          _phoneNumber?.isoCode ?? _parseCountry(widget.initialCountryCode);

      _phoneTextController.text = _phoneNumber?.nsn ?? '';
    }

    if (oldWidget.serverError != widget.serverError) {
      _validateAndUpdateError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final errorBorderColor = widget.errorBorderColor ?? theme.colorScheme.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'phone'.tr,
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

        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCountryButton(theme),

              SizedBox(width: 8.w),

              Expanded(
                child: CustomTextField(
                  controller: _phoneTextController,
                  focusNode: widget.focusNode,
                  hint: 'enter_your_phone'.tr,
                  keyboardType: TextInputType.phone,
                  textInputAction: widget.textInputAction,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  readOnly: widget.readOnly,
                  inputFormatters: widget.inputFormatters,
                  fontSize: widget.fontSize,
                  hintFontSize: widget.hintFontSize,
                  fillColor: widget.fillColor,
                  borderColor: _errorText != null
                      ? errorBorderColor
                      : widget.borderColor,
                  focusedBorderColor: _errorText != null
                      ? errorBorderColor
                      : widget.focusedBorderColor,
                  errorBorderColor: errorBorderColor,
                  borderRadius: widget.borderRadius,
                  contentPadding: widget.contentPadding,
                  showBorder: widget.showBorder,
                  showError: false,
                  prefixIcon: Icons.phone,
                  externalValidator: _runValidator,
                  onChanged: _handleChanged,
                  onEditingComplete: _handleEditingComplete,
                  onSubmitted: (_) {
                    widget.onSubmitted?.call(
                      widget.phoneController?.value ?? _phoneNumber,
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        if (_errorText != null && _errorText!.isNotEmpty)
          CustomValidatorWidget(message: _errorText!),
      ],
    );
  }

  String _flagEmoji(IsoCode code) {
    return String.fromCharCodes(
      code.name.toUpperCase().codeUnits.map((letter) => letter + 127397),
    );
  }

  String _dialCode(IsoCode code) {
    final international = PhoneNumber(isoCode: code, nsn: '').international;

    final match = RegExp(r'^\+(\d+)').firstMatch(international);

    return match == null ? '' : '+${match.group(1)}';
  }

  String? _validatePhoneNumber(PhoneNumber? phone) {
    if (phone == null || phone.nsn.trim().isEmpty) {
      return 'phone_required'.tr;
    }

    try {
      if (!phone.isValid()) {
        return 'phone_invalid'.tr;
      }
    } catch (error) {
      debugPrint('Phone validation error: $error');
      return 'phone_invalid'.tr;
    }

    return null;
  }

  void _validateAndUpdateError() {
    if (!_hasAttemptedValidation) return;

    final localError = _validatePhoneNumber(
      widget.phoneController?.value ?? _phoneNumber,
    );

    final error = localError ?? widget.serverError;

    if (_errorText != error) {
      setState(() {
        _errorText = error;
      });
    }
  }

  String? _runValidator() {
    _hasAttemptedValidation = true;

    final localError = _validatePhoneNumber(
      widget.phoneController?.value ?? _phoneNumber,
    );

    final error = localError ?? widget.serverError;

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

  void _selectCountry(Country country) {
    final isoCode = _parseCountry(country.countryCode);

    final updatedPhone = PhoneNumber(
      isoCode: isoCode,
      nsn: _phoneTextController.text,
    );

    setState(() {
      _selectedCountry = isoCode;
      _phoneNumber = updatedPhone;
    });

    widget.phoneController?.value = updatedPhone;
    widget.onChanged?.call(updatedPhone);

    _validateAndUpdateError();

    Get.back<void>();
  }

  void _showCountryPicker() {
    if (!widget.enabled || widget.readOnly) return;

    FocusScope.of(context).unfocus();

    _searchController.clear();
    _filteredCountries = List<Country>.from(_countries);

    Get.bottomSheet<void>(
      StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          void searchCountries(String value) {
            final query = value.trim().toLowerCase();

            setSheetState(() {
              _filteredCountries = _countries.where((country) {
                return _countryName(
                      sheetContext,
                      country,
                    ).toLowerCase().contains(query) ||
                    country.name.toLowerCase().contains(query) ||
                    country.countryCode.toLowerCase().contains(query) ||
                    country.phoneCode.contains(query);
              }).toList();
            });
          }

          return Container(
            height: 0.85.sh,
            decoration: BoxDecoration(
              color: Theme.of(sheetContext).scaffoldBackgroundColor,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(Dimensions.radiusDefault.r),
              ),
            ),
            child: Column(
              children: [
                const CustomSheetHandle(),

                _buildCountryHeader(sheetContext),

                _buildCountrySearch(searchCountries),

                SizedBox(height: 10.h),

                Expanded(
                  child: _filteredCountries.isEmpty
                      ? Center(child: Text('no_results_found'.tr))
                      : ListView.builder(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: _filteredCountries.length,
                          itemBuilder: (context, index) {
                            final country = _filteredCountries[index];

                            final isSelected =
                                _selectedCountry.name == country.countryCode;

                            return ListTile(
                              leading: Text(
                                country.flagEmoji,
                                style: TextStyle(fontSize: 26.sp),
                              ),
                              title: Text(
                                _countryName(context, country),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('+${country.phoneCode}'),
                                  if (isSelected) ...[
                                    SizedBox(width: 8.w),
                                    Icon(
                                      Icons.check,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ],
                                ],
                              ),
                              onTap: () => _selectCountry(country),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  Widget _buildCountryHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'choose_your_country'.tr,
              style: TextStyle(
                fontSize: Dimensions.fontSizeLarge.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Get.back<void>(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _buildCountrySearch(ValueChanged<String> onChanged) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: CustomTextField(
        hint: 'search'.tr,
        prefixIcon: Icons.search,
        controller: _searchController,
        borderRadius: Dimensions.radiusDefault.r,
        onChanged: onChanged,
      ),
    );
  }

  void _handleChanged(String value) {
    final updatedPhone = PhoneNumber(isoCode: _selectedCountry, nsn: value);

    setState(() {
      _phoneNumber = updatedPhone;
    });

    widget.phoneController?.value = updatedPhone;
    widget.onChanged?.call(updatedPhone);

    _validateAndUpdateError();
  }

  void _handleEditingComplete() {
    if (widget.nextFocus != null) {
      FocusScope.of(context).requestFocus(widget.nextFocus!);
      return;
    }

    widget.onEditingComplete?.call();
  }

  Widget _buildCountryButton(ThemeData theme) {
    final backgroundColor =
        widget.fillColor ??
        theme.inputDecorationTheme.fillColor ??
        theme.cardColor;

    final normalBorderColor =
        widget.borderColor ?? theme.disabledColor.withValues(alpha: 0.5);

    final borderColor = _errorText != null
        ? (widget.errorBorderColor ?? theme.colorScheme.error)
        : normalBorderColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _showCountryPicker,
        borderRadius: BorderRadius.circular(widget.borderRadius.r),
        child: Container(
          height: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          decoration: BoxDecoration(
            color: backgroundColor,
            border: Border.all(
              color: borderColor,
              width: widget.showBorder ? 1 : 0,
            ),
            borderRadius: BorderRadius.circular(widget.borderRadius.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _flagEmoji(_selectedCountry),
                style: TextStyle(fontSize: 21.sp),
              ),
              SizedBox(width: 5.w),
              Text(
                _dialCode(_selectedCountry),
                style: TextStyle(
                  fontSize: widget.fontSize ?? Dimensions.fontSizeDefault.sp,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                size: 18.sp,
                color: theme.disabledColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
