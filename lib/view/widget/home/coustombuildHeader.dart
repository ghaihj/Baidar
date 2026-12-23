import 'package:baider_app/bloc/reminder/reminder_cubit.dart';
import 'package:baider_app/bloc/reminder/reminder_state.dart';
import 'package:baider_app/bloc/settings/locale_cubit.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:baider_app/view/widget/reminder/notifications_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoustombuildHeader extends StatelessWidget {
  const CoustombuildHeader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(
                  Icons.menu,
                  color:
                      Theme.of(context).appBarTheme.iconTheme?.color ??
                      AppColors.primarycolor,
                ),
                onPressed: () {
                  // ✅ افتح الـ drawer
                  Scaffold.of(context).openDrawer();
                },
              ),
              Spacer(),
              Text(
                AppTranslations.tr(locale, 'home_title'),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color:
                      Theme.of(context).textTheme.titleLarge?.color ??
                      AppColors.primarycolor,
                ),
              ),
              Spacer(),
              // زر الإشعارات (اختياري)
              // ✅ زر الإشعارات + badge
              BlocBuilder<ReminderCubit, ReminderState>(
                builder: (context, state) {
                  int dueCount = 0;
                  if (state is ReminderLoaded) {
                    dueCount = state.dueCount;
                  }

                  return Stack(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.notifications_outlined,
                          color:
                              Theme.of(context).textTheme.titleLarge?.color ??
                              AppColors.primarycolor,
                        ),
                        onPressed: () {
                          _showNotifications(context, locale);
                        },
                      ),
                      // ✅ Badge (العداد الأحمر)
                      if (dueCount > 0)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Text(
                              dueCount > 9 ? '9+' : dueCount.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // استدعيناها فوق بال ontap
  void _showNotifications(BuildContext context, Locale locale) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const NotificationsSheet(),
    );
  }
}
