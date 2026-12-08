import 'package:baider_app/bloc/plants/plantsstate.dart';
import 'package:baider_app/core/constant/app_regions.dart';
import 'package:baider_app/data/datasource/remote/plants_data.dart';
import 'package:baider_app/data/model/plantsmodel.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PlantsCubit extends Cubit<PlantsState> {
  final PlantsData plantsData;

  // لحفظ الفلاتر الحالية عشان نستعملها بالـ reload
  int? _categoryId;
  String? _selectedRegion;
  String? _selectedSeason;
  String? _searchQuery;

  PlantsCubit(this.plantsData) : super(PlantsInitial());

  /// تحميل النباتات حسب الفئة + الفلاتر
  /// تحميل النباتات حسب الفئة + الفلاتر
  Future<void> loadPlants({
    required int categoryId,
    String? region,
    String? season,
    String? search,
  }) async {
    _categoryId = categoryId;
    _selectedRegion = region; // ← ✅ نخزّن صغير
    _selectedSeason = season;
    _searchQuery = search;

    emit(PlantsLoading());
    try {
      // ✅ حوّل صغير → كبير بس وقت الـ API
      final apiRegion = (region != null && region.isNotEmpty)
          ? AppRegions.toFilterValue(region) // ← southern → Southern
          : null;

      var data = await plantsData.getPlants(
        categoryId: categoryId,
        region: apiRegion, // ← ✅ نبعت Northern (كبير) للباك
        season: season,
        search: search,
      );

      List<PlantsModel> plants = data
          .map((json) => PlantsModel.fromJson(json))
          .toList();

      emit(
        PlantsLoaded(
          plants: plants,
          selectedRegion: region, // ← ✅ نخزّن صغير بالـ state (للعرض)
          selectedSeason: season,
        ),
      );
    } catch (e) {
      emit(PlantsError(e.toString()));
    }
  }

  /// تغيير فلتر المنطقة
  /// تغيير فلتر المنطقة
  Future<void> changeRegion(String? region) async {
    if (_categoryId == null) return;
    // ✅ خزّن القيمة الصغيرة (للعرض)
    await loadPlants(
      categoryId: _categoryId!,
      region: region, // ← ✅ صغير، ما حولناه
      season: _selectedSeason,
      search: _searchQuery,
    );
  }

  /// تغيير فلتر الموسم
  Future<void> changeSeason(String? season) async {
    if (_categoryId == null) return;
    await loadPlants(
      categoryId: _categoryId!,
      region: _selectedRegion,
      season: season,
      search: _searchQuery,
    );
  }

  /// البحث
  Future<void> searchPlants(String query) async {
    if (_categoryId == null) return;
    await loadPlants(
      categoryId: _categoryId!,
      region: _selectedRegion,
      season: _selectedSeason,
      search: query,
    );
  }

  /// إعادة المحاولة لو صار خطأ
  Future<void> retry() async {
    if (_categoryId == null) return;
    await loadPlants(
      categoryId: _categoryId!,
      region: _selectedRegion,
      season: _selectedSeason,
      search: _searchQuery,
    );
  }
}
