import 'package:baider_app/data/datasource/remote/favourite_data.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:baider_app/bloc/favorites/favorites_state.dart';
import 'package:baider_app/data/model/plantsmodel.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final FavoriteData _favoriteData;

  List<PlantsModel> _allFavorites = [];
  String _searchQuery = '';

  FavoritesCubit(this._favoriteData) : super(FavoritesInitial());

  /// جلب كل المفضلة
  Future<void> loadFavorites() async {
    emit(FavoritesLoading());
    try {
      var data = await _favoriteData.getFavorites();

      // ✅ اقرأ plant + notes + planted_at من كل عنصر
      _allFavorites = data.map((item) {
        final plantJson = item['plant'] as Map<String, dynamic>;
        plantJson['id'] = item['id'];
        plantJson['notes'] = item['notes'];
        plantJson['planted_at'] = item['planted_at'];
        return PlantsModel.fromJson(plantJson);
      }).toList();

      _searchQuery = '';
      _emitLoaded();
    } on DioException catch (e) {
      print('❌ تفاصيل الخطأ: ${e.response?.data}');
      emit(FavoritesError(e.response?.data?['message'] ?? e.toString()));
    } catch (e) {
      emit(FavoritesError(e.toString()));
    }
  }

  void searchFavorites(String query) {
    // <----------- حطيتها هون مشان ما اعمل setstate
    _searchQuery = query;
    _emitLoaded();
  }

  // دالة داخلية: تصدر القائمة المفلترة
  void _emitLoaded() {
    final filtered = _searchQuery.isEmpty
        ? _allFavorites
        : _allFavorites.where((plant) {
            final name = plant.name.toLowerCase();
            return name.contains(_searchQuery.toLowerCase());
          }).toList();
    emit(FavoritesLoaded(favorites: filtered));
  }

  // إزالة نبتة من المفضلة
  Future<void> removeFavorite(int plantId, int userid) async {
    final current = state;
    if (current is! FavoritesLoaded) return;

    _allFavorites = _allFavorites
        .where((plant) => plant.id != plantId)
        .toList();
    _emitLoaded();

    try {
      await _favoriteData.removeFavorite(plantId);
    } on DioException catch (e) {
      // 👈 وأيضاً هنا عند الحذف أو الإضافة
      print('❌ تفاصيل الخطأ من السيرفر: ${e.response?.data}');
      await loadFavorites();
    } catch (e) {
      await loadFavorites();
    }
  }
}
