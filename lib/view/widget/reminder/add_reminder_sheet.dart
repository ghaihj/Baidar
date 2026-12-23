import 'package:baider_app/bloc/reminder/reminder_cubit.dart';
import 'package:baider_app/bloc/settings/locale_cubit.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddReminderSheet extends StatefulWidget {
  final int userPlantId;      // ✅ id نبتة المستخدم (من الباك)
  final String plantName;     // ✅ اسم النبتة (للإشعار)

  const AddReminderSheet({
    super.key,
    required this.userPlantId,
    required this.plantName,
  });

  @override
  State<AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<AddReminderSheet> {
  // ✅ الأنواع المدعومة (لو زاد الباك، ضيف هون بس)
  static const List<Map<String, dynamic>> _types = [
    {'value': 'watering', 'icon': Icons.water_drop},
    {'value': 'fertilizing', 'icon': Icons.grain},
  ];

  String _type = 'watering';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  int _repeatDays = 3;
  bool _isSaving = false;

  Color _typeColor(String type) =>
      type == 'watering' ? Colors.blue : Colors.orange;

  // ================== التاريخ والوقت ==================
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  // ================== اختيار النوع ==================
  void _pickType(Locale locale) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,   // ✅ theme-aware
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  AppTranslations.tr(locale, 'reminder_type'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primarycolor,
                  ),
                ),
              ),
              ..._types.map((t) {
                final value = t['value'] as String;
                final isSelected = _type == value;
                return ListTile(
                  leading: Icon(t['icon'] as IconData, color: _typeColor(value)),
                  title: Text(
                    AppTranslations.tr(locale, value),
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle,
                          color: AppColors.primarycolor)
                      : null,
                  tileColor: isSelected
                      ? AppColors.primarycolor.withOpacity(0.1)
                      : null,
                  onTap: () {
                    setState(() => _type = value);
                    Navigator.pop(context);
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ================== الحفظ ==================
  Future<void> _save(Locale locale) async {
    setState(() => _isSaving = true);

    final dueAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final success = await context.read<ReminderCubit>().createReminder(
      userPlantId: widget.userPlantId,
      type: _type,
      nextDueAt: dueAt,
      frequencyDays: _repeatDays > 0 ? _repeatDays : null,
      plantName: widget.plantName,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppTranslations.tr(locale, 'reminder_added')),
          backgroundColor: AppColors.primarycolor,
        ),
      );
    }
  }

  // ================== Helpers ==================
  String get _dateLabel {
    return '${_selectedDate.day.toString().padLeft(2, '0')}/'
        '${_selectedDate.month.toString().padLeft(2, '0')}/'
        '${_selectedDate.year}';
  }

  String get _timeLabel {
    final hour = _selectedTime.hourOfPeriod == 0 ? 12 : _selectedTime.hourOfPeriod;
    final minute = _selectedTime.minute.toString().padLeft(2, '0');
    final period = _selectedTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  /// ✅ شكل الحقل - بياخد الألوان من الثيم تلقائياً
  Widget _field({required Widget child}) {
    final inputTheme = Theme.of(context).inputDecorationTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: inputTheme.fillColor,           // ← من الثيم
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: child,
    );
  }

  Widget _label(Locale locale, String key) => Text(
        AppTranslations.tr(locale, key),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.primarycolor,
        ),
      );

  // ================== Build ==================
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return Container(
          decoration: BoxDecoration(
            // ✅ theme-aware: بيضا بالفاتح / داكنة بالداكن
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, locale),
                const SizedBox(height: 20),

                // === نوع التذكير ===
                _label(locale, 'reminder_type'),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _pickType(locale),
                  borderRadius: BorderRadius.circular(10),
                  child: _field(
                    child: Row(
                      children: [
                        Icon(_types.firstWhere(
                              (t) => t['value'] == _type,
                            )['icon'] as IconData,
                          color: _typeColor(_type)),
                        const SizedBox(width: 8),
                        Text(
                          AppTranslations.tr(locale, _type),
                          style: TextStyle(
                            color:
                                Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.keyboard_arrow_down,
                            color: Theme.of(context).textTheme.bodySmall?.color),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // === التاريخ + الوقت ===
                _label(locale, 'next_reminder_time'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        child: _field(
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today,
                                  size: 18,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color),
                              const SizedBox(width: 8),
                              Text(_dateLabel,
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: _pickTime,
                        child: _field(
                          child: Row(
                            children: [
                              Icon(Icons.access_time,
                                  size: 18,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color),
                              const SizedBox(width: 8),
                              Text(_timeLabel,
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.color)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // === فترة التكرار ===
                _label(locale, 'repeat_interval'),
                const SizedBox(height: 8),
                _buildStepper(context, locale),
                const SizedBox(height: 24),

                // === الأزرار ===
                _buildButtons(context, locale),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================== الرأس ==================
  Widget _buildHeader(BuildContext context, Locale locale) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primarycolor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.notifications_active_outlined,
              color: AppColors.primarycolor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            AppTranslations.tr(locale, 'add_reminder'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primarycolor,
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.close,
              color: Theme.of(context).textTheme.bodyLarge?.color),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  // ================== عداد التكرار (+/-) ==================
  Widget _buildStepper(BuildContext context, Locale locale) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        // ✅ theme-aware
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withOpacity(0.05)
            : Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Text(AppTranslations.tr(locale, 'every'),
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color)),
          const Spacer(),
          _stepButton(icon: Icons.remove, isPlus: false, onTap: () {
            if (_repeatDays > 1) setState(() => _repeatDays--);
          }),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('$_repeatDays',
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primarycolor)),
          ),
          _stepButton(icon: Icons.add, isPlus: true, onTap: () {
            setState(() => _repeatDays++);
          }),
          const SizedBox(width: 8),
          Text(AppTranslations.tr(locale, 'days'),
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color)),
        ],
      ),
    );
  }

  Widget _stepButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isPlus,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isPlus
              ? AppColors.primarycolor
              : Theme.of(context).dividerColor,   // ✅ theme-aware
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isPlus
              ? Colors.white
              : Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }

  // ================== الأزرار ==================
  Widget _buildButtons(BuildContext context, Locale locale) {
    return Row(
      children: [
        // === Save reminder ===
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving ? null : () => _save(locale),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primarycolor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : Text(AppTranslations.tr(locale, 'save_reminder')),
          ),
        ),
        const SizedBox(width: 12),
        // === Cancel ===
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primarycolor,
              side: const BorderSide(color: AppColors.primarycolor),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(AppTranslations.tr(locale, 'cancel')),
          ),
        ),
      ],
    );
  }
}