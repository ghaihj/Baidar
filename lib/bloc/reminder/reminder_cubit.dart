import 'package:baider_app/core/services/notification_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:baider_app/bloc/reminder/reminder_state.dart';
import 'package:baider_app/data/datasource/remote/reminder/reminder_data.dart';
import 'package:baider_app/data/model/reminder_model.dart';

class ReminderCubit extends Cubit<ReminderState> {
  final ReminderData _reminderData;
  final NotificationService _notificationService;

  ReminderCubit(this._reminderData, this._notificationService)
    : super(ReminderInitial());
  Future<void> _scheduleBackendReminders(List<ReminderModel> reminders) async {
    for (final reminder in reminders) {
      try {
        // تجاهل المعرف غير الصالح
        if (reminder.id <= 0) {
          print('⚠️ Invalid reminder ID: ${reminder.id}');
          continue;
        }

        print('''
  ========== REMINDER DEBUG ==========
   ID: ${reminder.id}
   UUID: ${reminder.uuid}
   Active: ${reminder.isActive}
   type: ${reminder.type}
   Next Due: ${reminder.nextDueAt}
   Now: ${DateTime.now()}
   Is Future: ${reminder.nextDueAt.isAfter(DateTime.now())}
   ===================================
   ''');

        // إذا كان التذكير معطلاً أو موعده مضى، ألغِ إشعاره
        if (!reminder.isActive || !reminder.nextDueAt.isAfter(DateTime.now())) {
          print('❌ Reminder ${reminder.id} will be canceled');

          await _notificationService.cancelReminder(reminder.id);
          continue;
        }

        final plantName = reminder.plant?.nameAr.trim().isNotEmpty == true
            ? reminder.plant!.nameAr
            : reminder.plant?.name.trim().isNotEmpty == true
            ? reminder.plant!.name
            : 'النبتة';

        final reminderType = reminder.type == 'watering'
            ? ReminderType.watering
            : ReminderType.fertilizing;

        await _notificationService.scheduleReminder(
          id: reminder.id,
          title: reminder.type == 'watering' ? 'حان وقت ري' : 'حان وقت تسميد',
          body:
              'حان وقت ${reminder.type == 'watering' ? 'ري' : 'تسميد'} '
              'نبتة "$plantName"',
          scheduledDate: reminder.nextDueAt,
          type: reminderType,
        );

        print(
          '✅ Local notification scheduled: '
          'ID=${reminder.id}, Date=${reminder.nextDueAt}',
        );
      } catch (e) {
        print('❌ Failed to schedule reminder ${reminder.id}: $e');
      }
    }
  }

  // جلب كل التذكيرات
  Future<void> loadReminders() async {
    emit(ReminderLoading());
    try {
      var data = await _reminderData.getReminders();
      List<ReminderModel> reminders = data
          .map((json) => ReminderModel.fromJson(json))
          .toList();

      // ترتيب حسب الأقرب موعداً
      reminders.sort((a, b) => a.nextDueAt.compareTo(b.nextDueAt));
      await _scheduleBackendReminders(reminders);
      emit(ReminderLoaded(reminders: reminders));
    } on DioException catch (e) {
      String errorMessage = 'فشل تحميل التذكيرات';
      if (e.response?.data is Map) {
        final data = e.response!.data as Map;
        if (data['message'] != null) {
          errorMessage = data['message'].toString();
        }
      }
      emit(ReminderError(errorMessage));
    } catch (e) {
      emit(ReminderError(e.toString()));
    }
  }

  Future<bool> createReminder({
    required int userPlantId,
    required String type,
    required DateTime nextDueAt,
    int? frequencyDays,
    String? plantName,
  }) async {
    try {
      final dateStr =
          '${nextDueAt.year}-${nextDueAt.month.toString().padLeft(2, '0')}-${nextDueAt.day.toString().padLeft(2, '0')} '
          '${nextDueAt.hour.toString().padLeft(2, '0')}:${nextDueAt.minute.toString().padLeft(2, '0')}:00';

      final response = await _reminderData.createReminder(
        userPlantId: userPlantId,
        type: type,
        nextDueAt: dateStr,
        frequencyDays: frequencyDays,
      );

      // ✅ بعد ما ينجح الحفظ عند الباك، جدّول الإشعار محلياً
      if (response['status'] == 'success') {
        final reminderId = response['data']['id'];

        await _notificationService.scheduleReminder(
          id: reminderId,
          title: type == 'watering' ? 'حان وقت ري' : 'حان وقت تسميد',
          body:
              'حان وقت ${type == 'watering' ? 'ري' : 'تسميد'} نبتة "${plantName ?? 'النبتة'}"',
          scheduledDate: nextDueAt,
          type: type == 'watering'
              ? ReminderType.watering
              : ReminderType.fertilizing,
        );
      }

      //  تحديث القائمة
      await loadReminders();
      return true;
    } on DioException catch (e) {
      print('❌ Create reminder error: ${e.response?.data}');
      String errorMessage = 'فشل إنشاء التذكير';
      if (e.response?.data is Map) {
        final data = e.response!.data as Map;
        if (data['message'] != null) {
          errorMessage = data['message'].toString();
        }
      }
      emit(ReminderError(errorMessage));
      return false;
    } catch (e) {
      emit(ReminderError(e.toString()));
      return false;
    }
  }

  // حذف تذكير
  Future<void> deleteReminder(String idOrUuid) async {
    final current = state;
    if (current is! ReminderLoaded) return;

    //  Optimistic: شيل من القائمة فوراً
    final updated = current.reminders
        .where((r) => r.id.toString() != idOrUuid && r.uuid != idOrUuid)
        .toList();
    emit(ReminderLoaded(reminders: updated));

    try {
      await _reminderData.deleteReminder(idOrUuid);
      print('✅ Reminder deleted');
    } on DioException catch (e) {
      print('❌ Delete reminder error: ${e.response?.data}');
      //  لو فشل، أعد تحميل القائمة
      await loadReminders();
    }
  }

  // تعطيل/تفعيل تذكير
  Future<void> toggleReminder(String idOrUuid, bool isActive) async {
    final current = state;
    if (current is! ReminderLoaded) return;

    try {
      await _reminderData.toggleReminder(
        idOrUuid: idOrUuid,
        isActive: isActive,
      );

      //  تحديث القائمة
      await loadReminders();
    } on DioException catch (e) {
      print('❌ Toggle reminder error: ${e.response?.data}');
    }
  }

  // عدد التذكيرات المستحقة (للـ badge)
  int get dueCount {
    if (state is ReminderLoaded) {
      return (state as ReminderLoaded).dueCount;
    }
    return 0;
  }
}
