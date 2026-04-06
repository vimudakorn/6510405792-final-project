import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../../../../core/providers/auth_provider.dart'; // Includes AuthState
import '../../../../core/services/google_sign_in_service.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widget/top_snackbar.dart';
import '../widgets/login/google_login_button_widget.dart';
import '../widgets/login/login_button_widget.dart';
import '../widgets/login/login_form_widget.dart';
import '../widgets/login/login_header_widget.dart';
import '../widgets/login/remember_widget.dart';
import '../widgets/logo_widget.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  late final FormGroup _form;

  @override
  void initState() {
    super.initState();
    _form = FormGroup({
      'email': FormControl<String>(
        value: '',
        validators: [Validators.required, Validators.email],
      ),
      'password': FormControl<String>(
        value: '',
        validators: [Validators.required, Validators.minLength(6)],
      ),
    });
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    // Clear previous errors from auth state
    ref.read(authControllerProvider.notifier).clearError();

    // Validate form
    if (!_form.valid) {
      _form.markAllAsTouched();
      return;
    }

    try {
      final email = _form.control('email').value as String;
      final password = _form.control('password').value as String;

      await ref
          .read(authControllerProvider.notifier)
          .login(email: email.trim(), password: password);
    } catch (e) {
      debugPrint('Login error: $e');
      if (mounted) {
        TopSnackBar.showError(context, 'Error during login: ${e.toString()}');
      }
    }
  }

  Future<void> _loginWithGoogle() async {
    // Clear previous errors from auth state
    ref.read(authControllerProvider.notifier).clearError();

    try {
      final googleSignInService = GoogleSignInService();
      final idToken = await googleSignInService.signIn();

      if (idToken == null) {
        // User cancelled Google Sign In
        return;
      }

      await ref.read(authControllerProvider.notifier).loginWithGoogle(idToken);
    } catch (e) {
      debugPrint('Google login error: $e');
      if (mounted) {
        TopSnackBar.showError(
          context,
          'Error during Google login: ${e.toString()}',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Fixed Logo at top right
            Positioned(top: 10.h, right: 24.w, child: const LogoWidget()),

            // Main content centered
            Center(
              heightFactor: 50.h,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: ReactiveForm(
                  formGroup: _form,
                  child: Column(
                    children: [
                      // Header
                      const LoginHeaderWidget(),

                      // Error message (using Freezed pattern matching)
                      authState.maybeWhen(
                        error: (message) => Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(10.w),
                          margin: EdgeInsets.only(bottom: 16.h),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(message, style: AppText.error),
                        ),
                        orElse: () => const SizedBox.shrink(),
                      ),

                      // Login form
                      const LoginFormWidget(),

                      // Remember me and Forgot password
                      Padding(
                        padding: EdgeInsets.only(top: 5.h, bottom: 15.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const RememberWidget(),
                            TextButton(
                              onPressed: () {
                                context.go('/auth/forgot-password');
                                debugPrint('Forgot password pressed');
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'ลืมรหัสผ่าน?',
                                style: AppText.linkButton.copyWith(
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Login button
                      LoginButtonWidget(
                        isLoading: authState.isLoading, // Uses extension method
                        onPressed: _login,
                      ),

                      // Divider
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: Divider(color: Colors.grey.shade300),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              child: Text(
                                'หรือ',
                                style: AppText.bodyMedium(context),
                              ),
                            ),
                            Expanded(
                              child: Divider(color: Colors.grey.shade300),
                            ),
                          ],
                        ),
                      ),

                      // Google login button
                      GoogleLoginButtonWidget(
                        isLoading: authState.isLoading, // Uses extension method
                        onPressed: _loginWithGoogle,
                      ),

                      // Sign up link
                      Padding(
                        padding: EdgeInsets.only(top: 24.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'ยังไม่มีบัญชี? ',
                              style: AppText.bodyMedium(context),
                            ),
                            TextButton(
                              onPressed: () {
                                context.go('/auth/register');
                                debugPrint('Sign up pressed');
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'สมัครสมาชิก',
                                style: AppText.linkButton.copyWith(
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
