import 'package:baider_app/bloc/reminder/reminder_cubit.dart';
import 'package:baider_app/bloc/reminder/reminder_state.dart';
import 'package:baider_app/bloc/settings/locale_cubit.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:baider_app/data/model/reminder_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationsSheet extends StatelessWidget {
  const NotificationsSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return BlocBuilder<ReminderCubit, ReminderState>(
          builder: (context, state) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // === الرأس ===
                  _buildHeader(context, locale),

                  // === المحتوى ===
                  Expanded(child: _buildContent(context, locale, state)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, Locale locale) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            AppTranslations.tr(locale, 'notifications'),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primarycolor,
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, color: AppColors.primarycolor),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, Locale locale, ReminderState state) {
    if (state is ReminderLoading || state is ReminderInitial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primarycolor),
      );
    }

    if (state is ReminderError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 8),
            Text(state.message),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<ReminderCubit>().loadReminders();
              },
              child: Text(AppTranslations.tr(locale, 'retry')),
            ),
          ],
        ),
      );
    }

    if (state is ReminderLoaded) {
      if (state.reminders.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.notifications_off_outlined, size: 64, color: AppColors.gray1),
              const SizedBox(height: 16),
              Text(
                AppTranslations.tr(locale, 'no_reminders'),
                style: TextStyle(fontSize: 16, color: AppColors.gray1),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.reminders.length,
        itemBuilder: (context, index) {
          return _buildReminderCard(context, locale, state.reminders[index]);
        },
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildReminderCard(
    BuildContext context,
    Locale locale,
    ReminderModel reminder,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: reminder.isDue
            ? reminder.typeColor.withOpacity(0.1)   // ✅ خلفية ملونة لو مستحق
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: reminder.isDue
              ? reminder.typeColor.withOpacity(0.3)
              : Theme.of(context).dividerColor,
        ),
      ),
      child: Row(
        children: [
          // ✅ أيقونة نوع التذكير
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: reminder.typeColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              reminder.icon,
              color: reminder.typeColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),

          // ✅ النصوص
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // اسم النبتة
                Text(
                  reminder.plant?.getLocalizedName(locale) ?? 'نبتة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 4),
                // نوع التذكير + الوقت المتبقي
                Row(
                  children: [
                    Text(
                      reminder.typeLabel,
                      style: TextStyle(
                        fontSize: 13,
                        color: reminder.typeColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '• ${reminder.timeRemaining}',
                      style: TextStyle(
                        fontSize: 13,
                        color: reminder.isDue ? Colors.red : AppColors.gray1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ✅ زر الحذف
          IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.red, size: 20),
            onPressed: () {
              context.read<ReminderCubit>().deleteReminder(
                reminder.id.toString(),
              );
            },
          ),
        ],
      ),
    );
  }
}