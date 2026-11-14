import 'package:baider_app/bloc/settings/locale_cubit.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:baider_app/core/services/settings_service.dart';
import 'package:baider_app/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Buildsoundsection extends StatefulWidget {
  const Buildsoundsection({Key? key}) : super(key: key);

  @override
  _BuildsoundsectionState createState() => _BuildsoundsectionState();
}

class _BuildsoundsectionState extends State<Buildsoundsection> {
  bool _soundsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSetting();
  }

  Future<void> _loadSetting() async {
    final enabled = await getIt<SettingsService>().getSoundsEnabled();
    if (mounted) {
      setState(() {
        _soundsEnabled = enabled;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(
                Icons.volume_up_outlined,
                color: AppColors.primarycolor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppTranslations.tr(locale, 'notification_sounds'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primarycolor,
                  ),
                ),
              ),
              Switch(
                value: _soundsEnabled,
                activeColor: AppColors.primarycolor,
                onChanged: (value) async {
                  setState(() {
                    _soundsEnabled = value;
                  });
                  await getIt<SettingsService>().setSoundsEnabled(value);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
