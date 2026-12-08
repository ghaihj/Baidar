import 'package:baider_app/linkapi.dart';
import 'package:dio/dio.dart';

class PlantsData {
  final Dio dio;
  PlantsData(this.dio);

  Future<List<dynamic>> getPlants({
    required int categoryId,
    String? region,
    String? season,
    String? search,
  }) async {
    var queryParams = <String, dynamic>{
      'category_id': categoryId,  // ← ✅ كبعتناه كـ query param
    };

    if (region != null && region.isNotEmpty) {
      queryParams['region'] = region;
    }
    if (season != null && season.isNotEmpty) {
      queryParams['season'] = season;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    // ✅ استعمل /api/plants مش /api/categories/{id}/plants
    var response = await dio.get(
      Applink.plants,  // ← ✅ /api/plants
      queryParameters: queryParams,
    );

    return response.data['data'];
  }
}