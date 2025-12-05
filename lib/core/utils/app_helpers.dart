import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:globilive/core/theme/colorscheme.dart';
import 'package:intl/intl.dart';

class AppHelpers {
  static Future<void> selectCountry(
    TextEditingController countryController,
    BuildContext context,
  ) async {
    showCountryPicker(
      context: context,
      showPhoneCode: false,
      countryListTheme: CountryListThemeData(
        backgroundColor: colorSchemeLight.surface,
        textStyle: TextStyle(color: colorSchemeLight.onSurface),
        inputDecoration: InputDecoration(
          labelText: 'Search',
          hintText: 'Search country',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      onSelect: (Country country) {
        countryController.text = country.name;
      },
    );
  }

  static Future<void> selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      controller.text = DateFormat('dd-MM-yyyy').format(picked);
    }
  }
}
