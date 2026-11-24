import 'package:baider_app/core/services/token_storage.dart';
import 'package:baider_app/data/datasource/remote/profile_data.dart';
import 'package:baider_app/di/injection.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:baider_app/bloc/profile/profile_state.dart';
import 'package:baider_app/data/model/profile_model.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileData profileData;

  ProfileCubit(this.profileData) : super(ProfileInitial());

  Future<void> loadProfile() async {
    emit(ProfileLoading());
    try {
      final userId = (await getIt<TokenStorage>().readUserId()) ?? 0;
      var data = await profileData.getProfile(userId);
      var profile = ProfileModel.fromJson(data);
      emit(ProfileLoaded(profile: profile));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    required String location,
  }) async {
    final current = state;
    if (current is! ProfileLoaded) return false;

    // setState: isUpdating = true (الزر يطلع loading)
    emit(current.copyWith(isUpdating: true));

    try {
      await profileData.updateProfile(
        name: name,
        email: email,
        location: location,
      );

      final updatedProfile = ProfileModel(
        id: current.profile.id,
        name: name,
        email: email,
        location: location,
        image: current.profile.image,
      );

      emit(ProfileLoaded(profile: updatedProfile, isUpdating: false));
      return true;
    } catch (e) {
      emit(current.copyWith(isUpdating: false)); // رجّع isUpdating = false
      emit(ProfileError(e.toString()));
      return false;
    }
  }

  /// تغيير كلمة المرور
  Future<bool> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final current = state;
    if (current is! ProfileLoaded) return false;

    emit(current.copyWith(isUpdating: true));

    try {
      await profileData.changePassword(
        userId: userId,
        oldPassword: currentPassword,
        newPassword: newPassword,
      );

      emit(current.copyWith(isUpdating: false));
      return true;
    } on DioException catch (e) {
      // ✅ استخرج رسالة الباك الفعلية
      print('❌ Change password error: ${e.response?.data}');

      String errorMessage;

      if (e.response?.statusCode == 422) {
        // ✅ Validation error - ممكن فيه errors object
        final data = e.response?.data;
        if (data is Map) {
          // الأولوية لـ message
          if (data['message'] != null) {
            errorMessage = data['message'].toString();
          }
          // لو فيه errors object (مثل Laravel validation)
          else if (data['errors'] != null) {
            final errors = data['errors'] as Map;
            // خد أول خطأ
            errorMessage = errors.values.first.toString();
          } else {
            errorMessage = 'فشل تغيير كلمة المرور';
          }
        } else {
          errorMessage = 'فشل تغيير كلمة المرور';
        }
      } else if (e.response?.statusCode == 401) {
        errorMessage = 'كلمة المرور القديمة غير صحيحة';
      } else {
        errorMessage = 'حدث خطأ، حاول مرة أخرى';
      }

      emit(ProfileError(errorMessage)); // ← ✅ رسالة واضحة
      return false;
    } catch (e) {
      print('❌ Other error: $e');
      emit(ProfileError('حدث خطأ غير متوقع'));
      return false;
    }
  }
}
