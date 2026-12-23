import 'package:baider_app/bloc/settings/locale_cubit.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// ✅ زر "إضافة تذكير" (pill) - ينحط فوق صورة النبتة
class AddReminderButton extends StatelessWidget {
  final VoidCallback onPressed;
  const AddReminderButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              // ✅ أبيض شبه شفاف - بيشتغل فوق الصورة بالوضعين
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.primarycolor,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  AppTranslations.tr(locale, 'add_reminder'),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primarycolor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}