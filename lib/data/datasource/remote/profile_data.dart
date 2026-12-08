import 'package:baider_app/linkapi.dart';
import 'package:dio/dio.dart';

class ProfileData {
  final Dio dio;
  ProfileData(this.dio);

  Future<Map<String, dynamic>> getProfile(int userid) async {
    final response = await dio.get('${Applink.profileBase}/$userid');
    return _responseMap(response.data, unwrapData: true);
  }

  // ✅ تحديث بيانات البروفايل (مطابق للباك)
  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String location,
    bool filterByLocation = false, // ← ✅ أضفنا هاد (الباك بدو إياه)
  }) async {
    final response = await dio.post(
      '${Applink.profileBase}/settings', // ← ✅ أضفنا /settings
      data: {
        'name': name,
        'email': email,
        'location': location,
        'filter_by_location': filterByLocation, // ← ✅
      },
    );
    return _responseMap(response.data);
  }

  /// ✅ NEW: تحديث بس filter_by_location (للـ toggle)
  Future<Map<String, dynamic>> updateFilterByLocation(bool value) async {
    final response = await dio.post(
      '${Applink.profileBase}/settings',
      data: {
        'filter_by_location': value,
        // ما نبعش location لأنه nullable بالباك
      },
    );
    return _responseMap(response.data);
  }

  Future<Map<String, dynamic>> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    final response = await dio.patch(
      '${Applink.profileBase}/$userId/change-password',
      data: {'old_password': oldPassword, 'password': newPassword},
    );
    return _responseMap(response.data);
  }

  Map<String, dynamic> _responseMap(dynamic value, {bool unwrapData = false}) {
    if (value is Map) {
      if (unwrapData && value['data'] != null) {
        return _responseMap(value['data'], unwrapData: true);
      }
      return Map<String, dynamic>.from(value);
    }

    if (value is List && value.length == 1) {
      return _responseMap(value.single, unwrapData: unwrapData);
    }

    throw FormatException(
      'Expected a profile response map or a single-item list, '
      'received ${value.runtimeType}.',
    );
  }
}
