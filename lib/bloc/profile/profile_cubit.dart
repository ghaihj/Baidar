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

    emit(current.copyWith(isUpdating: true));

    try {
      await profileData.updateProfile(
        name: name,
        email: email,
        location: location,
        // filterByLocation ما بنمرّرو - بياخد default = false
      );

      // ✅ حدّث الـ profile بالـ state
      final updatedProfile = ProfileModel(
        id: current.profile.id,
        name: name,
        email: email,
        location: location,
        filterByLocation: current.profile.filterByLocation,
        image: current.profile.image,
      );

      emit(ProfileLoaded(profile: updatedProfile, isUpdating: false));
      return true;
    } on DioException catch (e) {
      // ✅ استخرج رسالة الباك
      print('❌ Update profile error: ${e.response?.data}');

      String errorMessage = 'فشل تحديث الملف الشخصي';
      if (e.response?.data is Map) {
        final data = e.response!.data as Map;
        if (data['message'] != null) {
          errorMessage = data['message'].toString();
        } else if (data['errors'] != null) {
          final errors = data['errors'] as Map;
          errorMessage = errors.values.first.toString();
        }
      }

      emit(current.copyWith(isUpdating: false));
      emit(ProfileError(errorMessage));
      return false;
    } catch (e) {
      print('❌ Other error: $e');
      emit(current.copyWith(isUpdating: false));
      emit(ProfileError('حدث خطأ غير متوقع'));
      return false;
    }
  }

  /// ✅ NEW: تفعيل/تعطيل الفلترة حسب الموقع
  Future<bool> toggleFilterByLocation(bool value) async {
    final current = state;
    if (current is! ProfileLoaded) return false;

    try {
      await profileData.updateFilterByLocation(value);

      // ✅ حدّث الـ state
      emit(
        ProfileLoaded(
          profile: current.profile.copyWith(filterByLocation: value),
        ),
      );
      return true;
    } on DioException catch (e) {
      print('❌ Toggle filter error: ${e.response?.data}');
      String errorMessage = 'فشل تحديث الإعداد';
      if (e.response?.data is Map) {
        final data = e.response!.data as Map;
        if (data['message'] != null) {
          errorMessage = data['message'].toString();
        }
      }
      emit(ProfileError(errorMessage));
      return false;
    } catch (e) {
      emit(ProfileError('حدث خطأ غير متوقع'));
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
