import 'package:baider_app/bloc/settings/locale_cubit.dart';
import 'package:baider_app/bloc/settings/theme_cubit.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:baider_app/view/widget/setting/buildlanguagesection.dart';
import 'package:baider_app/view/widget/setting/buildlocationfiltertoggle.dart';
import 'package:baider_app/view/widget/setting/buildnotificationsection.dart';
import 'package:baider_app/view/widget/setting/buildsoundsection.dart';
import 'package:baider_app/view/widget/setting/buildthemesection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Settingpage extends StatefulWidget {
  const Settingpage({Key? key}) : super(key: key);

  @override
  State<Settingpage> createState() => _SettingpageState();
}

class _SettingpageState extends State<Settingpage> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return Scaffold(
              backgroundColor: Colors.grey[50],
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: AppColors.primarycolor),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                title: Text(
                  AppTranslations.tr(locale, 'setting'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primarycolor,
                  ),
                ),
                centerTitle: true,
              ),
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // === 1) Theme ===
                        buildThemeSection(locale, themeMode, context),

                        const Divider(height: 1),

                        // === 2) Language ===
                        buildLanguageSection(locale, context),

                        const Divider(height: 1),

                        // === 3) Notification ===
                        NotificationSection(),
                        const Divider(height: 1),
                        // ✅ ضيف ويدجت فلتر الموقع
                        BuildLocationFilterToggle(),

                        const Divider(height: 1),

                        // === 4) Notification sounds ===
                        Buildsoundsection(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
