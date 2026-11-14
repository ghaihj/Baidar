import 'package:baider_app/bloc/settings/theme_cubit.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:baider_app/view/widget/setting/buildradiobutton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// قسم الثيم (Light / Dark)
  Widget buildThemeSection(
    Locale locale,
    ThemeMode themeMode,
    BuildContext context,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان القسم
          Row(
            children: [
              Icon(
                Icons.wb_sunny_outlined,
                color: AppColors.primarycolor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                AppTranslations.tr(locale, 'theme'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primarycolor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // الخيارات
          Row(
            children: [
              Expanded(
                child: buildRadioButton(
                  label: AppTranslations.tr(locale, 'light_mode'),
                  isSelected: themeMode == ThemeMode.light,
                  onTap: () {
                    context.read<ThemeCubit>().setTheme(ThemeMode.light);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: buildRadioButton(
                  label: AppTranslations.tr(locale, 'dark_mode'),
                  isSelected: themeMode == ThemeMode.dark,
                  onTap: () {
                    context.read<ThemeCubit>().setTheme(ThemeMode.dark);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }