 import 'package:baider_app/bloc/settings/locale_cubit.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:baider_app/view/widget/setting/buildradiobutton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// قسم اللغة (English / Arabic)
  Widget buildLanguageSection(Locale locale, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.language, color: AppColors.primarycolor, size: 24),
              const SizedBox(width: 12),
              Text(
                AppTranslations.tr(locale, 'language'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primarycolor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: buildRadioButton(
                  label: 'English',
                  isSelected: locale.languageCode == 'en',
                  onTap: () {
                    context.read<LocaleCubit>().changeLanguage('en');
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: buildRadioButton(
                  label: 'العربية',
                  isSelected: locale.languageCode == 'ar',
                  onTap: () {
                    context.read<LocaleCubit>().changeLanguage('ar');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
