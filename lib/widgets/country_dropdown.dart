import 'package:flutter/material.dart';

class CountryDropdown extends StatelessWidget {
  final String selectedCountry;
  final List<String> countries;
  final ValueChanged<String> onChanged;

  const CountryDropdown({
    super.key,
    required this.selectedCountry,
    required this.countries,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8EEDC)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: selectedCountry,
          items: [
            const DropdownMenuItem(
              value: 'All countries',
              child: Text('🌍 All countries'),
            ),
            ...countries.map((country) {
              return DropdownMenuItem(value: country, child: Text(country));
            }),
          ],
          onChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ),
    );
  }
}
