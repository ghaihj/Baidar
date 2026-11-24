import 'package:baider_app/bloc/auth/checkauth/authcubit.dart';
import 'package:baider_app/bloc/auth/signup/signupstate.dart';
import 'package:baider_app/core/services/token_storage.dart';  // ← ✅ ضف
import 'package:baider_app/data/datasource/remote/auth/signup_data.dart';
import 'package:baider_app/di/injection.dart';  // ← ✅ ضف
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignupCubit extends Cubit<Signupstate> {
  final SignUpData signUpData;
  bool isshowpasswoed = true;
  final AuthCubit authCubit;
  SignupCubit(this.signUpData, this.authCubit) : super(Signupinitail());

  Future<void> signup(String email, String username, String password) async {
    emit(Signuploading());
    try {
      final data = await signUpData.signup(email, username, password);
      
      // ✅ print عشان تشوف شكل JSON
      print('=== SIGNUP RESPONSE ===');
      print(data);
      print('======================');
      
      // ✅ خزّن userId (عدّل الـ key حسب شكل JSON)
      final userId = data['data']['id'] ?? data['user']['id'] ?? data['id'];
      if (userId != null) {
        await getIt<TokenStorage>().saveUserId(userId);
        print('✅ Saved userId: $userId');
      } else {
        print('❌ userId not found in response');
      }
      
      await authCubit.setAuthenticated(data['token']);
      if (data['status'] == 'success') {
        emit(Signupsecuess());
      } else {
        emit(Signupfaliuar(data['message'] ?? 'error'));
      }
    } on DioException catch (e) {
      emit(Signupfaliuar(e.response?.data?['message'] ?? 'error'));
    }
  }

  showPassword() {
    isshowpasswoed = isshowpasswoed == true ? false : true;
    emit(SignupShowPassword());
  }
}