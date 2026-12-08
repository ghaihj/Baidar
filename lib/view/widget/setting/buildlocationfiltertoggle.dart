import 'package:baider_app/bloc/profile/profile_cubit.dart';
import 'package:baider_app/bloc/profile/profile_state.dart';
import 'package:baider_app/bloc/settings/locale_cubit.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/constant/app_regions.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BuildLocationFilterToggle extends StatelessWidget {
  const BuildLocationFilterToggle({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            bool isEnabled = false;
            String userLocation = '';

            if (state is ProfileLoaded) {
              isEnabled = state.profile.filterByLocation;
              userLocation = state.profile.location;
            }

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ العنوان + الأيقونة
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primarycolor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.location_on,
                          color: AppColors.primarycolor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppTranslations.tr(
                                locale,
                                'enable_location_filter',
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primarycolor,
                              ),
                            ),
                            if (userLocation.isNotEmpty)
                              Text(
                                AppRegions.getLocalizedName(
                                  userLocation,
                                  locale,
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.gray1,
                                ),
                              ),
                          ],
                        ),
                      ),
                      // ✅ الـ Switch
                      Switch(
                        value: isEnabled,
                        activeColor: AppColors.primarycolor,
                        onChanged: (value) {
                          context.read<ProfileCubit>().toggleFilterByLocation(
                            value,
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // ✅ وصف تحت العنوان
                  Text(
                    AppTranslations.tr(locale, 'location_filter_desc'),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.gray1,
                      height: 1.4,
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
