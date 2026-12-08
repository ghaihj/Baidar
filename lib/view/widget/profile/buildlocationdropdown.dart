import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/constant/app_regions.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:flutter/material.dart';

class BuildLocationDropdown extends StatefulWidget {
  final Locale locale;
  final String initialValue;        // القيمة الحالية من الباك
  final ValueChanged<String> onChanged;  // callback لما المستخدم يختار

  const BuildLocationDropdown({
    Key? key,
    required this.locale,
    required this.initialValue,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<BuildLocationDropdown> createState() => _BuildLocationDropdownState();
}

class _BuildLocationDropdownState extends State<BuildLocationDropdown> {
  late String _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant BuildLocationDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    // ✅ لو الـ initialValue اتغير من الخارج، حدّث
    if (oldWidget.initialValue != widget.initialValue) {
      _selectedValue = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Label
          Text(
            AppTranslations.tr(widget.locale, 'your_location'),
            style: TextStyle(fontSize: 12, color: AppColors.gray1),
          ),
          // ✅ Dropdown
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedValue.isEmpty ? null : _selectedValue,
              isExpanded: true,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primarycolor,
              ),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primarycolor,
              ),
              hint: Text(
                AppTranslations.tr(widget.locale, 'select_location'),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontWeight: FontWeight.w400,
                ),
              ),
              items: AppRegions.all.map((region) {
                return DropdownMenuItem<String>(
                  value: region,
                  child: Text(
                    AppRegions.getLocalizedName(region, widget.locale),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null && newValue != _selectedValue) {
                  setState(() {
                    _selectedValue = newValue;
                  });
                  widget.onChanged(newValue);  // ✅ نبعت القيمة الجديدة للخارج
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}