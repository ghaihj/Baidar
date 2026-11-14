import 'package:baider_app/core/constant/app_colors.dart';
import 'package:flutter/material.dart';

/// زر اختيار دائري (Radio Button)
Widget buildRadioButton({
  required String label,
  required bool isSelected,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Row(
      children: [
        // الدائرة
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? AppColors.primarycolor : Colors.grey,
              width: 2,
            ),
          ),
          child: isSelected
              ? Center(
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primarycolor,
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(width: 8),
        // النص
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isSelected ? AppColors.primarycolor : Colors.grey,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ],
    ),
  );
}
