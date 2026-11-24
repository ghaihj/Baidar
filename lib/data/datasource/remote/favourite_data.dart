import 'package:baider_app/linkapi.dart';
import 'package:dio/dio.dart';

class FavoriteData {
  final Dio dio;
  FavoriteData(this.dio);

  /// جلب كل النباتات المفضلة (لصفحة Favorites)
  Future<List<dynamic>> getFavorites() async {
    var response = await dio.get(Applink.favorites);
    return response.data['data'];
  }

  /// إضافة نبتة للمفضلة
  Future<Map<String, dynamic>> addFavorite(
    int plantId,
    int userid,
    String plantat,
    String notes,
  ) async {
    print(
      'Sending Add Favorite -> plantId: $plantId, userId: $userid, date: $plantat',
    );
    var response = await dio.post(
      Applink.favoritesAdd,
      data: {
        'plant_id': plantId,
        'planted_at': plantat,
        'notes': notes,
        'user_id': userid,
      },
    );

    return response.data;
  }

  // إزالة نبتة من المفضلة
  Future<Map<String, dynamic>> removeFavorite(int userPlantId) async {
    var response = await dio.delete(
      '${Applink.favorites}/$userPlantId/remove',
    );
    return response.data;
  }

  /// فحص هل النبتة بالمفضلة (للزر القلب)
  Future<bool> checkFavorite(int plantId) async {
    var response = await dio.get('${Applink.favorites}/$plantId/check');
    return response.data['data']['is_favorite'] ?? false;
  }

  /// ✅ تحديث ملاحظات/تاريخ نبتة بالمفضلة
  Future<Map<String, dynamic>> updateFavorite(
    int userPlantId,
    String plantedAt,
    String notes,
  ) async {
    var response = await dio.patch(
      '${Applink.favorites}/$userPlantId', // PUT /my-plants/{plantId}
      data: {
        'planted_at': plantedAt,
        'notes': notes,
      },
    );
    return response.data;
  }
}
