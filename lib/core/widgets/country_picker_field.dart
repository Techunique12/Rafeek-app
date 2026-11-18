import 'package:country_picker/country_picker.dart';
import 'package:country_search/country_search.dart' as country_search;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/widgets/custom_dropdown_field.dart';
import 'package:rafeek_app/core/widgets/custom_sheet_handle.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/util/dimensions.dart';

class CountryPickerField extends StatefulWidget {
  const CountryPickerField({
    super.key,
    this.selectedCountry,
    this.onCountryChanged,
    this.country = 'EG',
  });

  final String? selectedCountry;
  final ValueChanged<String>? onCountryChanged;
  final String country;

  @override
  State<CountryPickerField> createState() => _CountryPickerFieldState();
}

class _CountryPickerFieldState extends State<CountryPickerField> {
  final TextEditingController _searchController = TextEditingController();

  final List<Country> _countries = CountryService().getAll();

  List<Country> _filteredCountries = [];

  String _selectedCountryCode = '';

  String _countryName(BuildContext context, Country country) {
    return country_search.CountryLocalizations.of(
      context,
    ).getCountryName(country.countryCode);
  }

  @override
  void initState() {
    super.initState();

    _filteredCountries = List.from(_countries);

    _selectedCountryCode = _resolveCountryCode(
      widget.selectedCountry ?? widget.country,
    );
  }

  String _resolveCountryCode(String value) {
    return _countries
            .firstWhereOrNull(
              (country) =>
                  country.countryCode.toUpperCase() == value.toUpperCase() ||
                  country.name.toLowerCase() == value.toLowerCase(),
            )
            ?.countryCode ??
        '';
  }

  @override
  void didUpdateWidget(covariant CountryPickerField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedCountry != widget.selectedCountry ||
        oldWidget.country != widget.country) {
      _selectedCountryCode = _resolveCountryCode(
        widget.selectedCountry ?? widget.country,
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectCountry(Country country, ValueChanged<String?> didChange) {
    setState(() {
      _selectedCountryCode = country.countryCode;
    });

    // Update the parent FormField.
    didChange(country.countryCode);

    widget.onCountryChanged?.call(country.countryCode);

    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final selectedCountry = _countries.firstWhereOrNull(
      (country) => country.countryCode == _selectedCountryCode,
    );

    return CustomDropdownFormField<String>(
      label: 'country'.tr,
      hint: 'choose_your_country'.tr,
      icon: Icons.location_on_outlined,
      initialValue: selectedCountry?.countryCode,
      required: true,
      items: _countries.map((country) {
        return DropdownMenuItem<String>(
          value: country.countryCode,
          child: Text(
            _countryName(context, country),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
          ),
        );
      }).toList(),
      onTap: (didChange) {
        _showCountryBottomSheet(didChange);
      },
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'please_select_country'.tr;
        }

        return null;
      },
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          _selectedCountryCode = value;
        });

        widget.onCountryChanged?.call(value);
      },
    );
  }

  void _showCountryBottomSheet(ValueChanged<String?> didChange) {
    FocusScope.of(context).unfocus();

    _searchController.clear();
    _filteredCountries = List.from(_countries);

    Get.bottomSheet<void>(
      StatefulBuilder(
        builder: (context, setSheetState) {
          void searchCountries(String value) {
            final query = value.trim().toLowerCase();

            setSheetState(() {
              _filteredCountries = _countries.where((country) {
                return _countryName(
                      context,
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
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(Dimensions.radiusDefault.r),
              ),
            ),
            child: Column(
              children: [
                const CustomSheetHandle(),

                _buildHeader(context),

                _buildSearch(searchCountries),

                SizedBox(height: 10.h),

                Expanded(
                  child: _filteredCountries.isEmpty
                      ? _buildEmptyState(context)
                      : _buildCountriesList(context, didChange),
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

  Widget _buildHeader(BuildContext context) {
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

  Widget _buildSearch(ValueChanged<String> onChanged) {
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

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Text(
        'no_results_found'.tr,
        style: TextStyle(fontSize: Dimensions.fontSizeDefault.sp),
      ),
    );
  }

  Widget _buildCountriesList(
    BuildContext context,
    ValueChanged<String?> didChange,
  ) {
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: _filteredCountries.length,
      itemBuilder: (context, index) {
        final country = _filteredCountries[index];

        final isSelected = _selectedCountryCode == country.countryCode;

        return ListTile(
          leading: Text(country.flagEmoji, style: TextStyle(fontSize: 26.sp)),
          title: Text(
            _countryName(context, country),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: Dimensions.fontSizeDefault.sp),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '+${country.phoneCode}',
                style: TextStyle(
                  fontSize: Dimensions.fontSizeSmall.sp,
                  color: Colors.grey,
                ),
              ),
              if (isSelected) ...[
                SizedBox(width: 8.w),
                Icon(
                  Icons.check,
                  size: 20.sp,
                  color: Theme.of(context).primaryColor,
                ),
              ],
            ],
          ),
          onTap: () {
            _selectCountry(country, didChange);
          },
        );
      },
    );
  }
}
