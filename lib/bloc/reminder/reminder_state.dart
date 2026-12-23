import 'package:baider_app/data/model/reminder_model.dart';

abstract class ReminderState {}

class ReminderInitial extends ReminderState {}

class ReminderLoading extends ReminderState {}

class ReminderLoaded extends ReminderState {
  final List<ReminderModel> reminders;

  ReminderLoaded({required this.reminders});

  // عداد التذكيرات المستحقة (للـ badge)
  int get dueCount => reminders.where((r) => r.isDue).length;
}

class ReminderError extends ReminderState {
  final String message;
  ReminderError(this.message);
}