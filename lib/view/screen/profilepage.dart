import 'package:baider_app/bloc/profile/profile_cubit.dart';
import 'package:baider_app/bloc/profile/profile_state.dart';
import 'package:baider_app/bloc/settings/locale_cubit.dart';
import 'package:baider_app/core/constant/app_colors.dart';
import 'package:baider_app/core/localization/translation.dart';
import 'package:baider_app/view/widget/profile/buildlocationdropdown.dart';
import 'package:baider_app/view/widget/profile/buildlogoutbuttom.dart';
import 'package:baider_app/view/widget/profile/buildpersonalinfocard.dart';
import 'package:baider_app/view/widget/profile/buildprofilecard.dart';
import 'package:baider_app/view/widget/profile/buildsavebuttom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Profilepage extends StatefulWidget {
  const Profilepage({Key? key}) : super(key: key);

  @override
  State<Profilepage> createState() => _ProfilepageState();
}

class _ProfilepageState extends State<Profilepage> {
  // Controllers للحقول
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  // متغيرات إظهار/إخفاء الباسورد
  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _isControllersInitialized = false;

  String _selectedLocation = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileCubit>().loadProfile();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              AppTranslations.tr(locale, 'profile'),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primarycolor,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                if (state is ProfileLoading || state is ProfileInitial) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primarycolor,
                    ),
                  );
                }
                if (state is ProfileError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 8),
                        Text(state.message),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            context.read<ProfileCubit>().loadProfile();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                if (state is ProfileLoaded) {
                  // ✅ ملء الـ controllers مرة وحدة بس
                  if (!_isControllersInitialized) {
                    _nameController.text = state.profile.name;
                    // ✅ خزّن الموقع بالمتغير بدل الـ controller
                    _selectedLocation = state.profile.location;
                    _isControllersInitialized = true;
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      _isControllersInitialized = false;
                      context.read<ProfileCubit>().loadProfile();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // === بطاقة الملف الشخصي ===
                          buildProfileCard(locale, state),
                          const SizedBox(height: 20),

                          // === بطاقة المعلومات الشخصية ===
                          buildPersonalInfoCard(locale, state),
                          const SizedBox(height: 20),

                          // ✅ ضف الـ dropdown هنا (لو ما هو جوا buildPersonalInfoCard)
                          BuildLocationDropdown(
                            locale: locale,
                            initialValue: _selectedLocation,
                            onChanged: (value) {
                              setState(() {
                                _selectedLocation = value;
                              });
                            },
                          ),
                          const SizedBox(height: 20),

                          // === عنوان "Edit your password" ===
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              AppTranslations.tr(locale, 'edit_password'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.gray1,
                              ),
                            ),
                          ),

                          // === بطاقة تغيير كلمة المرور ===
                          _buildPasswordCard(locale),
                          const SizedBox(height: 24),

                          // === زر Save changes ===
                          // بـ _buildContent أو وين ما كنت بتحط زر الحفظ:
                          BuildSaveButton(
                            locale: locale,
                            isUpdating: state.isUpdating,
                            onPressed: () async {
                              final userId = state.profile.id;

                              // ✅ 1) حدّث الموقع (لو اتغير)
                              if (_selectedLocation != state.profile.location) {
                                await context.read<ProfileCubit>().updateProfile(
                                  name: _nameController.text,
                                  email: state.profile.email,
                                  location:
                                      _selectedLocation, // ← ✅ الموقع الجديد
                                );
                              }

                              // ✅ 2) غيّر الباسورد (لو ملّاه)
                              if (_currentPasswordController.text.isNotEmpty &&
                                  _newPasswordController.text.isNotEmpty) {
                                bool success = await context
                                    .read<ProfileCubit>()
                                    .changePassword(
                                      userId: userId,
                                      currentPassword:
                                          _currentPasswordController.text,
                                      newPassword: _newPasswordController.text,
                                    );

                                if (!mounted) return;

                                String message;
                                Color color;
                                if (success) {
                                  message = AppTranslations.tr(
                                    locale,
                                    'password_changed_success',
                                  );
                                  color = AppColors.primarycolor;
                                  _currentPasswordController.clear();
                                  _newPasswordController.clear();
                                } else {
                                  final cubitState = context
                                      .read<ProfileCubit>()
                                      .state;
                                  if (cubitState is ProfileError) {
                                    message = cubitState.message;
                                  } else {
                                    message = AppTranslations.tr(
                                      locale,
                                      'password_changed_error',
                                    );
                                  }
                                  color = Colors.red;
                                }

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(message),
                                    backgroundColor: color,
                                    duration: const Duration(seconds: 3),
                                  ),
                                );
                              }

                              // ✅ 3) لو الموقع اتغير، عرض SnackBar
                              if (_selectedLocation != state.profile.location &&
                                  mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppTranslations.tr(
                                        locale,
                                        'profile_updated_success',
                                      ),
                                    ),
                                    backgroundColor: AppColors.primarycolor,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 20),

                          // === زر Log Out ===
                          Buildlogoutbuttom(locale: locale),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        );
      },
    );
  }

  // ============================== يجب نقلها الى صفحة أخرى ====================================
  /// بطاقة تغيير كلمة المرور
  Widget _buildPasswordCard(Locale locale) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Current password
          _buildPasswordField(
            label: AppTranslations.tr(locale, 'current_password'),
            controller: _currentPasswordController,
            isVisible: _showCurrentPassword,
            onToggleVisibility: () {
              setState(() {
                _showCurrentPassword = !_showCurrentPassword;
              });
            },
          ),
          const Divider(),
          // New password
          _buildPasswordField(
            label: AppTranslations.tr(locale, 'new_password'),
            controller: _newPasswordController,
            isVisible: _showNewPassword,
            onToggleVisibility: () {
              setState(() {
                _showNewPassword = !_showNewPassword;
              });
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// حقل كلمة المرور (مع زر إظهار/إخفاء)
  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool isVisible,
    required VoidCallback onToggleVisibility,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.gray1)),
          TextField(
            controller: controller,
            obscureText: !isVisible,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              isDense: true,
              suffixIcon: IconButton(
                icon: Icon(
                  isVisible ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.primarycolor,
                  size: 20,
                ),
                onPressed: onToggleVisibility,
              ),
            ),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
