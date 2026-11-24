import 'package:baider_app/bloc/plants%20detalis/plantsdetilsstate.dart';
import 'package:baider_app/data/datasource/remote/favourite_data.dart';
import 'package:baider_app/view/widget/plant_details/add_plant_info_sheet.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:baider_app/data/model/plantsmodel.dart';

class PlantDetailsCubit extends Cubit<PlantDetailsState> {
  final FavoriteData favoriteData;
  final PlantsModel plant;
  final int userId; // ← ✅ ضفنا userId
  final bool isAlreadyFavorite;

  PlantDetailsCubit(
    this.favoriteData,
    this.plant,
    this.userId, {
    this.isAlreadyFavorite = false,
  }) : super(PlantDetailsInitial());

  /// فحص حالة الـ favorite وعرض البيانات
  Future<void> loadDetails() async {
    emit(PlantDetailsLoading());
    try {
      print('=== loadDetails ===');
      print('isAlreadyFavorite: $isAlreadyFavorite');

      // ✅ لو من المفضلة، skip checkFavorite وخليه favorite=true
      if (isAlreadyFavorite) {
        emit(PlantDetailsLoaded(plant: plant, isFavorite: true));
        return;
      }

      // ✅ لو من plantspage، فحص بالباك
      final isFavorite = await favoriteData.checkFavorite(plant.id);
      print('✅ checkFavorite returned: $isFavorite');
      emit(PlantDetailsLoaded(plant: plant, isFavorite: isFavorite));
    } catch (e) {
      print('❌ checkFavorite error: $e');
      // ✅ fallback لـ isAlreadyFavorite
      emit(PlantDetailsLoaded(plant: plant, isFavorite: isAlreadyFavorite));
    }
  }

  /// تبديل حالة المفضلة
  Future<void> toggleFavorite(BuildContext context, Locale locale) async {
    final current = state;
    if (current is! PlantDetailsLoaded) return;

    if (!current.isFavorite) {
      // === جزء الإضافة (يفتح dialog للتاريخ + الملاحظة) ===
      final result = await showModalBottomSheet<Map<String, dynamic>>(
        context: context, // ← ✅ ضروري
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => AddPlantInfoSheet(
          // ← ✅ ضروري
          locale: locale,
          plantName: plant.getLocalizedName(locale),
        ),
      );

      if (result == null) return;

      final plantedAt = result['planted_at'] as String;
      final notes = result['notes'] as String;

      emit(current.copyWith(isFavorite: true));

      try {
        await favoriteData.addFavorite(plant.id, userId, plantedAt, notes);
      } on DioException catch (e) {
        print('❌ Add error: ${e.response?.data}');
        emit(current.copyWith(isFavorite: false));
      }
    } else {
  // === جزء الحذف ===
  emit(current.copyWith(isFavorite: false));

  try {
    // ✅ استعمل userPlantId
    final idToRemove = plant.userPlantId ?? plant.id;
    await favoriteData.removeFavorite(idToRemove);  // ← بس id واحد
    print('✅ Removed (userPlantId: $idToRemove)');
    Navigator.of(context).pop();
  } on DioException catch (e) {
    print('❌ Remove error: ${e.response?.data}');
    emit(current.copyWith(isFavorite: true));
  }
}
  }

  /// ✅ تحديث الملاحظة + تاريخ الزراعة
  Future<void> updateNotes({
    required String plantedAt,
    required String notes,
  }) async {
    final current = state;
    if (current is! PlantDetailsLoaded) return;

    // ✅ Optimistic update: حدّث الـ plant فوراً
    final updatedPlant = PlantsModel(
      id: current.plant.id,
      userPlantId: plant.userPlantId,
      name: current.plant.name,
      nameAr: current.plant.nameAr,
      image: current.plant.image,
      description: current.plant.description,
      descriptionAr: current.plant.descriptionAr,
      categoryId: current.plant.categoryId,
      region: current.plant.region,
      regionAr: current.plant.regionAr,
      season: current.plant.season,
      soilType: current.plant.soilType,
      soilTypeAr: current.plant.soilTypeAr,
      phmin: current.plant.phmin,
      phmax: current.plant.phmax,
      humiditymin: current.plant.humiditymin,
      humiditymax: current.plant.humiditymax,
      water: current.plant.water,
      waterAr: current.plant.waterAr,
      sunlight: current.plant.sunlight,
      sunlightAr: current.plant.sunlightAr,
      irrigation: current.plant.irrigation,
      frequency: current.plant.frequency,
      frequencyAr: current.plant.frequencyAr,
      minSunlight: current.plant.minSunlight,
      maxSunlight: current.plant.maxSunlight,
      plantingStartMonth: current.plant.plantingStartMonth,
      plantingEndMonth: current.plant.plantingEndMonth,
      harvestStartMonth: current.plant.harvestStartMonth,
      harvestEndMonth: current.plant.harvestEndMonth,
      plantSpacing: current.plant.plantSpacing,
      fertilization: current.plant.fertilization,
      fertilizationAr: current.plant.fertilizationAr,
      notes: notes, // ← ✅ حدّث
      plantedAt: plantedAt, // ← ✅ حدّث
      regionEn: current.plant.regionEn,
      tempmaxc: current.plant.tempmaxc,
      tempminc: current.plant.tempminc,
      wateringfrequency: current.plant.wateringfrequency,
      commondiseases: current.plant.commondiseases,
    );

    emit(
      PlantDetailsLoaded(plant: updatedPlant, isFavorite: current.isFavorite),
    );

    // ✅ API call لتحديث بالباك
    try {
      await favoriteData.updateFavorite(plant.userPlantId ?? plant.id, plantedAt, notes);
      print('✅ Notes updated: date=$plantedAt, notes=$notes');
    } on DioException catch (e) {
      print('❌ Update notes error: ${e.response?.data}');
      // ✅ لو فشل، رجّع الحالة القديمة
      emit(current);
    }
  }
}
