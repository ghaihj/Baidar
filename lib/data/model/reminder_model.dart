import 'package:flutter/material.dart';

class ReminderModel {
  final int id;
  final String uuid;
  final int userPlantId;
  final String type;           // 'watering' أو 'fertilizing'
  final DateTime nextDueAt;
  final int? frequencyDays;
  final bool isActive;
  final ReminderPlantModel? plant;  // بيانات النبتة (من relation)

  const ReminderModel({
    required this.id,
    required this.uuid,
    required this.userPlantId,
    required this.type,
    required this.nextDueAt,
    this.frequencyDays,
    required this.isActive,
    this.plant,
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    // ✅ next_due_at ممكن ييجي بصيغ مختلفة
    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return ReminderModel(
      id: json['id'] ?? 0,
      uuid: json['uuid']?.toString() ?? '',
      userPlantId: json['user_plant_id'] ?? 0,
      type: json['type']?.toString() ?? 'watering',
      nextDueAt: parseDate(json['next_due_at']),
      frequencyDays: json['frequency_days'],
      isActive: json['is_active'] ?? true,
      plant: json['user_plant'] != null
          ? ReminderPlantModel.fromJson(json['user_plant']['plant'])
          : null,
    );
  }

  /// ✅ هل التذكير مستحق الحين؟
  bool get isDue => nextDueAt.isBefore(DateTime.now()) || nextDueAt.isAtSameMomentAs(DateTime.now());

  /// ✅ كم باقي على موعد التذكير
  String get timeRemaining {
    final now = DateTime.now();
    final diff = nextDueAt.difference(now);

    if (diff.isNegative) {
      // ✅ تأخر - كم يوم تأخر
      final overdue = now.difference(nextDueAt);
      if (overdue.inHours < 1) return 'قبل ${overdue.inMinutes} دقيقة';
      if (overdue.inDays < 1) return 'قبل ${overdue.inHours} ساعة';
      return 'قبل ${overdue.inDays} يوم';
    }

    if (diff.inMinutes < 1) return 'الحين';
    if (diff.inHours < 1) return 'بعد ${diff.inMinutes} دقيقة';
    if (diff.inDays < 1) return 'بعد ${diff.inHours} ساعة';
    if (diff.inDays < 7) return 'بعد ${diff.inDays} يوم';
    return 'بعد ${diff.inDays ~/ 7} أسبوع';
  }

  /// ✅ أيقونة حسب نوع التذكير
  IconData get icon {
    switch (type) {
      case 'watering':
        return Icons.water_drop;
      case 'fertilizing':
        return Icons.grain;
      default:
        return Icons.notifications;
    }
  }

  /// ✅ اسم نوع التذكير بالعربي
  String get typeLabel {
    switch (type) {
      case 'watering':
        return 'ري';
      case 'fertilizing':
        return 'تسميد';
      default:
        return 'تذكير';
    }
  }

  /// ✅ لون حسب نوع التذكير
  Color get typeColor {
    switch (type) {
      case 'watering':
        return Colors.blue;
      case 'fertilizing':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }
}

/// ✅ نموذج مبسط للنبتة داخل التذكير
class ReminderPlantModel {
  final int id;
  final String name;
  final String nameAr;
  final String image;

  const ReminderPlantModel({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.image,
  });

  factory ReminderPlantModel.fromJson(Map<String, dynamic> json) {
    return ReminderPlantModel(
      id: json['id'] ?? 0,
      name: json['name_en']?.toString() ?? '',
      nameAr: json['name_ar']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
    );
  }

  String getLocalizedName(Locale locale) {
    return locale.languageCode == 'ar' ? nameAr : name; 
  }
}