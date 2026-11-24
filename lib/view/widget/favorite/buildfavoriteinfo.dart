import 'package:baider_app/bloc/plants%20detalis/plant_details_cubit.dart';
import 'package:baider_app/bloc/plants%20detalis/plantsdetilsstate.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// ✅ قسم تاريخ الزراعة + الملاحظات (يظهر بس لو favorite)
Widget buildFavoriteInfo(
  BuildContext context,
  Locale locale,
  PlantDetailsLoaded state,
) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.primarycolor.withOpacity(0.08), // خلفية خضراء فاتحة
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.primarycolor.withOpacity(0.2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // === تاريخ الزراعة ===
        if (state.plant.plantedAt != null) ...[
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                color: AppColors.primarycolor,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                '${AppTranslations.tr(locale, 'planted_on')}: ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primarycolor,
                ),
              ),
              Text(
                _formatDate(state.plant.plantedAt!),
                style: TextStyle(fontSize: 14, color: AppColors.primarycolor),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],

        // === الملاحظات ===
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // العنوان
            Row(
              children: [
                Icon(
                  Icons.note_outlined,
                  color: AppColors.primarycolor,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  AppTranslations.tr(locale, 'my_notes'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primarycolor,
                  ),
                ),
              ],
            ),
            // زر Edit
            GestureDetector(
              onTap: () {
                _showEditNotesDialog(context, locale, state);
              },
              child: Row(
                children: [
                  Text(
                    AppTranslations.tr(locale, 'edit'),
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.primarycolor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.edit, color: AppColors.primarycolor, size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // نص الملاحظة
        Text(
          state.plant.notes != null && state.plant.notes!.isNotEmpty
              ? state.plant.notes!
              : AppTranslations.tr(locale, 'no_notes'),
          style: TextStyle(
            fontSize: 13,
            color: state.plant.notes != null && state.plant.notes!.isNotEmpty
                ? Colors.black87
                : Colors.grey,
            height: 1.4,
          ),
        ),
      ],
    ),
  );
}

/// صيغة التاريخ: 2026-11-15 → 15/11/2026
String _formatDate(String dateStr) {
  try {
    final parts = dateStr.split('T').first.split('-');
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  } catch (e) {
    return dateStr;
  }
}

/// فتح dialog لتعديل الملاحظة
void _showEditNotesDialog(
  BuildContext context,
  Locale locale,
  PlantDetailsLoaded state,
) {
  final cubit = context.read<PlantDetailsCubit>();
  final notesController = TextEditingController(text: state.plant.notes ?? '');
  DateTime? selectedDate;

  // لو فيه تاريخ موجود، حوله لـ DateTime
  if (state.plant.plantedAt != null) {
    try {
      final parts = state.plant.plantedAt!.split('T').first.split('-');
      selectedDate = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    } catch (e) {
      selectedDate = null;
    }
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // === العنوان + زر إغلاق ===
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppTranslations.tr(locale, 'edit_notes'),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primarycolor,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () => Navigator.pop(dialogContext),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // === حقل التاريخ ===
                  Text(
                    AppTranslations.tr(locale, 'planting_date'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primarycolor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.light(
                                primary: AppColors.primarycolor,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: AppColors.primarycolor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              selectedDate != null
                                  ? _formatDate(
                                      '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}',
                                    )
                                  : AppTranslations.tr(locale, 'select_date'),
                              style: TextStyle(
                                fontSize: 16,
                                color: selectedDate != null
                                    ? AppColors.primarycolor
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // === حقل الملاحظات ===
                  Text(
                    AppTranslations.tr(locale, 'notes_optional'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primarycolor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SafeArea(
                    child: TextField(
                      controller: notesController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: AppTranslations.tr(locale, 'notes_hint'),
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppColors.primarycolor),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // === زر Save ===
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        // ✅ جهّز البيانات
                        final dateStr = selectedDate != null
                            ? '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}'
                            : state.plant.plantedAt ?? '';
                        final notes = notesController.text;

                        // ✅ نادي الـ Cubit لتحديث الملاحظة
                        cubit.updateNotes(plantedAt: dateStr, notes: notes);

                        // ✅ اقفل الـ dialog
                        Navigator.pop(dialogContext);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primarycolor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        AppTranslations.tr(locale, 'save'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
