import 'package:baider_app/linkapi.dart';
import 'package:dio/dio.dart';

class ReminderData {
  final Dio dio;
  ReminderData(this.dio);

  // جلب كل التذكيرات للمستخدم
  Future<List<dynamic>> getReminders() async {
    var response = await dio.get(Applink.reminders);
    return response.data['data'];
  }

  // إنشاء تذكير جديد
  Future<Map<String, dynamic>> createReminder({
    required int userPlantId,
    required String type,           // 'watering' أو 'fertilizing'
    required String nextDueAt,      // صيغة: 2026-12-10 08:00:00
    int? frequencyDays,
    String? uuid,                   // اختياري - الباك بيولده لو ما بعتو
  }) async {
    var response = await dio.post(
      Applink.reminders,
      data: {
        'user_plant_id': userPlantId,
        'type': type,
        'next_due_at': nextDueAt,
        'frequency_days': frequencyDays,
        if (uuid != null) 'uuid': uuid,
      },
    );
    return response.data;
  }

  // حذف تذكير (بالـ id أو uuid)
  Future<Map<String, dynamic>> deleteReminder(String idOrUuid) async {
    var response = await dio.delete(
      '${Applink.reminders}/$idOrUuid',
    );
    return response.data;
  }

  // تعطيل/تفعيل تذكير (لو الباك يدعم update)
  // لو ما عندك endpoint للتحديث، استعمل createReminder بدالها
  Future<Map<String, dynamic>> toggleReminder({
    required String idOrUuid,
    required bool isActive,
  }) async {
    var response = await dio.patch(
      '${Applink.reminders}/$idOrUuid',
      data: {
        'is_active': isActive,
      },
    );
    return response.data;
  }
}