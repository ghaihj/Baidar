import 'package:baider_app/core/constant/app_colors.dart';
import 'package:flutter/material.dart';

/// ✅ ويدجت dropdown موحّد - يستعمل للمنطقة والموسم
class BuildFilterDropdown extends StatefulWidget {
  final Locale locale;
  final String label; // "Select Region" / "Select Season"
  final String allLabel; // "All Regions" / "All Seasons"
  final List<String> options; // قائمة القيم (region values / season values)
  final String Function(String, Locale) localizeOption; // دالة الترجمة
  final String selectedValue; // القيمة المختارة حالياً
  final ValueChanged<String?> onChanged;

  const BuildFilterDropdown({
    Key? key,
    required this.locale,
    required this.label,
    required this.allLabel,
    required this.options,
    required this.localizeOption,
    required this.selectedValue,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<BuildFilterDropdown> createState() => _BuildFilterDropdownState();
}

class _BuildFilterDropdownState extends State<BuildFilterDropdown> {
  @override
  Widget build(BuildContext context) {
    // ✅ NEW: تأكد إن الـ value موجود بالـ items
    final validValues = <String>['', ...widget.options];
    final safeValue = validValues.contains(widget.selectedValue)
        ? widget.selectedValue
        : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.label,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.gray1,
              fontWeight: FontWeight.w500,
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: safeValue, // ← ✅ بدّلت widget.selectedValue لـ safeValue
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
              items: [
                DropdownMenuItem<String>(
                  value: '',
                  child: Text(widget.allLabel),
                ),
                ...widget.options.map((option) {
                  return DropdownMenuItem<String>(
                    value: option,
                    child: Text(widget.localizeOption(option, widget.locale)),
                  );
                }),
              ],
              onChanged: widget.onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
