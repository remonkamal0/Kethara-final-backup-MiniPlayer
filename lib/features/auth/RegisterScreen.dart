import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/color_managers.dart';
import '../../core/constants/text_styles.dart';
import '../auth/login_screen.dart';
import 'custom_widgets/Custom_Text_Field.dart';
import 'custom_widgets/SocialButton.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final churchController = TextEditingController();
  final phoneController = TextEditingController();

  final supabase = Supabase.instance.client;
  StreamSubscription<AuthState>? _authSub;

  static const _redirectDeepLink = 'com.qeitharakids://login-callback';

  bool _isLoading = false;
  bool _googleLoading = false;
  bool _facebookLoading = false;
  bool _appleLoading = false; // ✅ Apple

  @override
  void initState() {
    super.initState();

    _authSub = supabase.auth.onAuthStateChange.listen((data) async {
      final event = data.event;
      final session = data.session;

      // لو عمل لوجين من جوجل / فيسبوك / أبل من شاشة الريجستر
      if (event == AuthChangeEvent.signedIn && session != null) {
        final user = session.user;
        if (user != null) {
          await _upsertUserRow(
            userId: user.id,
            email: user.email ?? '',
            name: user.userMetadata?['full_name'] ??
                user.email?.split('@').first ??
                'User',
            church: null,
            phoneNumber: null,
          );
        }

        if (!mounted) return;
        // رجوع لشاشة اللوجين
        Navigator.of(context).pushReplacementNamed('/kLogin');
      }
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    churchController.dispose();
    phoneController.dispose();
    _authSub?.cancel();
    super.dispose();
  }

  void showSnackBar(String message, {Color color = ColorManagers.kRed}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyles.regular.copyWith(color: Colors.white),
        ),
        backgroundColor: color,
      ),
    );
  }

  /// حفظ بيانات اليوزر في جدول public.users
  Future<void> _upsertUserRow({
    required String userId,
    required String email,
    required String name,
    String? church,
    String? phoneNumber,
  }) async {
    try {
      await supabase.from('users').upsert({
        'user_id': userId,
        'email': email,
        'name': name,
        'church': church,
        'phone_number': phoneNumber,
      });
    } catch (e) {
      debugPrint('UPSERT users ERROR: $e');
    }
  }

  Future<void> registerUser() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;
    final church = churchController.text.trim();
    final phoneNumber = phoneController.text.trim();

    if (name.isEmpty) return showSnackBar('من فضلك أدخل الاسم الكامل');
    if (!email.contains('@')) {
      return showSnackBar('من فضلك أدخل بريدًا إلكترونيًا صحيحًا');
    }
    if (password.length < 6) {
      return showSnackBar('كلمة المرور يجب ألا تقل عن 6 أحرف');
    }
    if (password != confirmPassword) {
      return showSnackBar('كلمتا المرور غير متطابقتين');
    }

    setState(() => _isLoading = true);

    try {
      final res = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      final user = res.user;
      if (user == null) {
        showSnackBar('فشل إنشاء الحساب. حاول مرة أخرى.');
        return;
      }

      await _upsertUserRow(
        userId: user.id,
        email: email,
        name: name,
        church: church.isEmpty ? null : church,
        phoneNumber: phoneNumber.isEmpty ? null : phoneNumber,
      );

      showSnackBar(
        'تم إنشاء الحساب! يمكنك الآن تسجيل الدخول.',
        color: Colors.green,
      );

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const Login()),
        );
      }
    } on AuthException catch (e) {
      showSnackBar(e.message);
    } catch (e) {
      debugPrint('REGISTER ERROR: $e');
      showSnackBar('حدث خطأ في التسجيل: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_googleLoading || _facebookLoading || _appleLoading) return;

    setState(() {
      _googleLoading = true;
    });

    try {
      await supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: _redirectDeepLink,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
    } on AuthException catch (e) {
      showSnackBar('خطأ في جوجل: ${e.message}');
    } catch (e) {
      showSnackBar('حصل خطأ أثناء تسجيل الدخول بجوجل');
      debugPrint('GOOGLE LOGIN ERROR: $e');
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  Future<void> _signInWithFacebook() async {
    if (_facebookLoading || _googleLoading || _appleLoading) return;

    setState(() {
      _facebookLoading = true;
    });

    try {
      await supabase.auth.signInWithOAuth(
        OAuthProvider.facebook,
        redirectTo: _redirectDeepLink,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
    } on AuthException catch (e) {
      showSnackBar('خطأ في فيسبوك: ${e.message}');
    } catch (e) {
      showSnackBar('حصل خطأ أثناء تسجيل الدخول بفيسبوك');
      debugPrint('FACEBOOK LOGIN ERROR: $e');
    } finally {
      if (mounted) setState(() => _facebookLoading = false);
    }
  }

  // ✅ Apple Sign In
  Future<void> _signInWithApple() async {
    if (_appleLoading || _googleLoading || _facebookLoading) return;

    setState(() {
      _appleLoading = true;
    });

    try {
      await supabase.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: _redirectDeepLink,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );
      // onAuthStateChange هيكمل upsert + رجوع لـ /kLogin
    } on AuthException catch (e) {
      showSnackBar('خطأ في Apple: ${e.message}');
    } catch (e) {
      showSnackBar('حصل خطأ أثناء تسجيل الدخول بـ Apple');
      debugPrint('APPLE LOGIN ERROR: $e');
    } finally {
      if (mounted) setState(() => _appleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final isTablet = width > 600;

    final double horizontalPadding = isTablet ? width * 0.2 : width * 0.08;
    final double fontSizeTitle = isTablet ? 30 : 24;
    final double fontSizeBody = isTablet ? 17 : 15;
    final double buttonWidth = isTablet ? width * 0.5 : width * 0.75;
    final double buttonFontSize = isTablet ? 18 : 16;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ColorManagers.kWhite),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const Login()),
            );
          },
        ),
        title: Text(
          'إنشاء حساب',
          style: TextStyles.semiBold.copyWith(
            color: ColorManagers.kWhite,
            fontSize: fontSizeTitle,
          ),
        ),
        centerTitle: true,
        backgroundColor: ColorManagers.kBlue,
      ),
      backgroundColor: ColorManagers.kWhite,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              Lottie.asset(
                'assets/images/logo_kids.json',
                height: 150,
                width: 150,
              ),
              const SizedBox(height: 10),
              Text(
                'قم بإنشاء حساب جديد ',
                textAlign: TextAlign.center,
                style: TextStyles.semiBold.copyWith(
                  color: ColorManagers.kBlack,
                  fontSize: fontSizeBody,
                ),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                labelName: 'الاسم الكامل',
                controller: nameController,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                labelName: 'البريد الإلكتروني',
                controller: emailController,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                labelName: 'كلمة المرور',
                isPassword: true,
                controller: passwordController,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                labelName: 'تأكيد كلمة المرور',
                isPassword: true,
                controller: confirmPasswordController,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                labelName: 'اسم الكنيسة',
                controller: churchController,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                labelName: 'رقم التليفون المحمول',
                controller: phoneController,
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: buttonWidth,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : registerUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManagers.kRed,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                      AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : Text(
                    'إنشاء الحساب',
                    style: TextStyles.bold.copyWith(
                      color: Colors.white,
                      fontSize: buttonFontSize,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed('/kLogin'),
                child: const Text(
                  'هل لديك حساب بالفعل؟',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: ColorManagers.kRed,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    Expanded(child: Divider(thickness: 1, color: Colors.grey)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        "أو سجل دخول عبر",
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(thickness: 1, color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SocialButton(
                    key: const Key("Google"),
                    assetPath: 'assets/images/google-color-svgrepo-com.png',
                    onTap: _googleLoading ? null : _signInWithGoogle,
                  ),
                  SocialButton(
                    assetPath: 'assets/images/facebook-svgrepo-com.png',
                    onTap: _facebookLoading ? null : _signInWithFacebook,
                  ),
                  SocialButton(
                    key: const Key("Apple"),
                    assetPath: 'assets/images/apple-svgrepo-com.png',
                    onTap: _appleLoading ? null : _signInWithApple,
                  ),
                ],
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}