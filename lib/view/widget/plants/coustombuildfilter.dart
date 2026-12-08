import 'package:baider_app/bloc/plants/plantscubit.dart';
import 'package:baider_app/bloc/plants/plantsstate.dart';
import 'package:baider_app/bloc/settings/locale_cubit.dart';
import 'package:baider_app/core/constant/app_regions.dart';
import 'package:baider_app/core/constant/app_seasons.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:baider_app/view/widget/plants/buildfilterdropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Coustombuildfilter extends StatelessWidget {
  const Coustombuildfilter({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return BlocBuilder<PlantsCubit, PlantsState>(
          builder: (context, state) {
            // ✅ خد القيم المختارة من state
            final selectedRegion = state is PlantsLoaded
                ? (state.selectedRegion ?? '')
                : '';
            final selectedSeason = state is PlantsLoaded
                ? (state.selectedSeason ?? '')
                : '';

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // ✅ فلتر المنطقة
                  Expanded(
                    child: BuildFilterDropdown(
                      locale: locale,
                      label: AppTranslations.tr(locale, 'select_region'),
                      allLabel: AppTranslations.tr(locale, 'all_regions'),
                      options: AppRegions.all,
                      localizeOption: (value, locale) =>
                          AppRegions.getLocalizedName(value, locale),
                      selectedValue: selectedRegion,
                      onChanged: (value) {
                        // ✅ استعمل changeRegion من كودك
                        context.read<PlantsCubit>().changeRegion(value ?? '');
                      },
                    ),
                  ),
                  const SizedBox(width: 12),

                  // ✅ فلتر الموسم
                  Expanded(
                    child: BuildFilterDropdown(
                      locale: locale,
                      label: AppTranslations.tr(locale, 'select_season'),
                      allLabel: AppTranslations.tr(locale, 'all_seasons'),
                      options: AppSeasons.all,
                      localizeOption: (value, locale) =>
                          AppSeasons.getLocalizedName(value, locale),
                      selectedValue: selectedSeason,
                      onChanged: (value) {
                        // ✅ استعمل changeSeason من كودك
                        context.read<PlantsCubit>().changeSeason(value ?? '');
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}