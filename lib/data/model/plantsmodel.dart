import 'package:baider_app/linkapi.dart';
import 'package:flutter/material.dart';

class PlantsModel {
  final int id;
  final int? userPlantId;
  final String name;
  final String nameAr;
  final String image;
  final String description;
  final String descriptionAr;
  final int categoryId;
  final String region; // المنطقة المناسبة
  final String regionEn;
  final String season; // الموسم (winter, summer, spring, autumn)
  final String regionAr;
  final String soilType;
  final String soilTypeAr;
  final String? notes;
  final String? plantedAt;
  final String phmin;
  final String phmax;
  final String tempminc;
  final String tempmaxc;
  final int humiditymin;
  final int humiditymax;
  final String water;
  final String wateringfrequency;
  final String waterAr;
  final String sunlight;
  final String sunlightAr;
  final String irrigation; // "40 mm/week"
  final String frequency; // "Twice per week"
  final String frequencyAr;
  final int minSunlight; // "6 hours"
  final int maxSunlight; // "8 hours"
  final int plantingStartMonth; // "March"
  final int plantingEndMonth; // "April"
  final int harvestStartMonth; // "July"
  final int harvestEndMonth; // "September"
  final int plantSpacing; // "50 cm"
  final String fertilization; // "NPK 20-20-20..."
  final String fertilizationAr;
  final String commondiseases; // "Late blight, Wilt..."

  const PlantsModel({
    required this.id,
    required this.userPlantId,
    required this.name,
    required this.nameAr,
    required this.image,
    required this.description,
    required this.descriptionAr,
    required this.categoryId,
    required this.region,
    required this.regionEn,
    required this.season,
    required this.regionAr,
    required this.soilType,
    required this.soilTypeAr,
    this.notes,
    this.plantedAt,
    required this.phmin,
    required this.phmax,
    required this.tempmaxc,
    required this.tempminc,
    required this.humiditymin,
    required this.humiditymax,
    required this.water,
    required this.wateringfrequency,
    required this.waterAr,
    required this.sunlight,
    required this.sunlightAr,
    required this.irrigation,
    required this.frequency,
    required this.frequencyAr,
    required this.minSunlight,
    required this.maxSunlight,
    required this.plantingStartMonth,
    required this.plantingEndMonth,
    required this.harvestStartMonth,
    required this.harvestEndMonth,
    required this.plantSpacing,
    required this.fertilization,
    required this.fertilizationAr,
    required this.commondiseases,
  });

  factory PlantsModel.fromJson(Map<String, dynamic> json) {
    // ✅ قراءة الكائنات المتداخلة بأمان
    final region = json['region'] as Map<String, dynamic>? ?? {};
    final soil = json['soil'] as Map<String, dynamic>? ?? {};
    final water = json['water'] as Map<String, dynamic>? ?? {};
    final temp = json['temperature'] as Map<String, dynamic>? ?? {};
    final humidity = json['humidity'] as Map<String, dynamic>? ?? {};
    final sunHours = json['sun_hours'] as Map<String, dynamic>? ?? {};
    final calendar = json['calendar'] as Map<String, dynamic>? ?? {};
    final category = json['category'] as Map<String, dynamic>? ?? {};

    return PlantsModel(
      id: json['id'] ?? 0,
      userPlantId: json['id'],
      name: json['name_en']?.toString() ?? '',
      nameAr: json['name_ar']?.toString() ?? '',
      image: json['image_url']?.toString() ?? '', // ← ✅ image_url
      description: json['description_en']?.toString() ?? '',
      descriptionAr: json['description_ar']?.toString() ?? '',
      categoryId: category['id'] ?? 0, // ← ✅ category.id
      region: region['name_en']?.toString() ?? '', // ← ✅ region.name_en
      regionAr: region['name_ar']?.toString() ?? '', // ← ✅ region.name_ar
      regionEn: region['name_en']?.toString() ?? '', // ← ✅
      season: json['season']?.toString() ?? '',
      soilType: soil['type_en']?.toString() ?? '', // ← ✅ soil.type_en
      soilTypeAr: soil['type_ar']?.toString() ?? '', // ← ✅ soil.type_ar
      phmin: soil['ph_min']?.toString() ?? '', // ← ✅ soil.ph_min
      phmax: soil['ph_max']?.toString() ?? '', // ← ✅ soil.ph_max
      tempminc: temp['min_c']?.toString() ?? '', // ← ✅ temperature.min_c
      tempmaxc: temp['max_c']?.toString() ?? '', // ← ✅ temperature.max_c
      humiditymin: humidity['min'] ?? 0, // ← ✅ humidity.min
      humiditymax: humidity['max'] ?? 0, // ← ✅ humidity.max
      water: water['amount_mm']?.toString() ?? '', // ← ✅ water.amount_mm
      waterAr: water['amount_mm']?.toString() ?? '',
      wateringfrequency:
          water['frequency']?.toString() ?? '', // ← ✅ water.frequency
      irrigation: water['amount_mm']?.toString() ?? '',
      frequency: water['frequency']?.toString() ?? '',
      frequencyAr: water['frequency']?.toString() ?? '',
      sunlight: sunHours['min']?.toString() ?? '',
      sunlightAr: sunHours['max']?.toString() ?? '',
      minSunlight: sunHours['min'] ?? 0, // ← ✅ sun_hours.min
      maxSunlight: sunHours['max'] ?? 0, // ← ✅ sun_hours.max
      plantingStartMonth: calendar['planting_start_month'] ?? 0, // ← ✅ calendar
      plantingEndMonth: calendar['planting_end_month'] ?? 0,
      harvestStartMonth: calendar['harvest_start_month'] ?? 0,
      harvestEndMonth: calendar['harvest_end_month'] ?? 0,
      plantSpacing: calendar['spacing_cm'] ?? 0, // ← ✅ calendar.spacing_cm
      fertilization: json['fertilization_notes']?.toString() ?? '',
      fertilizationAr: json['fertilization_notes']?.toString() ?? '',
      commondiseases: json['common_diseases']?.toString() ?? '',
      notes: json['notes']?.toString(),
      plantedAt: json['planted_at']?.toString(),
    );
  }

  /// يرجع الاسم حسب اللغة الحالية
  String getLocalizedName(Locale locale) {
    return locale.languageCode == 'ar' ? nameAr : name;
  }

  String getLocalizedDescription(Locale locale) {
    return locale.languageCode == 'ar' ? descriptionAr : description;
  }

  String getLocalizedRegion(Locale locale) {
    return locale.languageCode == 'ar' ? regionAr : region;
  }

  String getLocalizedSoilType(Locale locale) {
    return locale.languageCode == 'ar' ? soilTypeAr : soilType;
  }

  String getLocalizedWater(Locale locale) {
    return locale.languageCode == 'ar' ? waterAr : water;
  }

  String getLocalizedSunlight(Locale locale) {
    return locale.languageCode == 'ar' ? sunlightAr : sunlight;
  }

  String getLocalizedFrequency(Locale locale) {
    return locale.languageCode == 'ar' ? frequencyAr : frequency;
  }

  String getLocalizedFertilization(Locale locale) {
    return locale.languageCode == 'ar' ? fertilizationAr : fertilization;
  }

  /// يرجع URL كامل للصورة
  String get imageUrl {
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    if (image.isEmpty) return '';
    final cleanPath = image.startsWith('/') ? image.substring(1) : image;
    return '${Applink.imagestaticplants}/$cleanPath';
  }
}
