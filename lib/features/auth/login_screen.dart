import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/color_managers.dart';
import '../../core/constants/text_styles.dart';
import '../home_screen/custom_bottom_nav_bar_main_home_screen.dart';
import 'custom_widgets/Custom_Text_Field.dart';
import 'custom_widgets/SocialButton.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final supabase = Supabase.instance.client;

  bool rememberMe = false;
  bool _googleLoading = false;
  bool _facebookLoading = false;
  bool _appleLoading = false; // ✅ تحميل تسجيل الدخول بأبل
  bool _isLoading = false; // تحميل تسجيل الدخول بالبريد
  StreamSubscription<AuthState>? _authSub;

  // لازم يطابق اللي في Supabase → Auth → URL Configuration
  static const String _redirectDeepLink = 'com.qeitharakids://login-callback';

  @override
  void initState() {
    super.initState();
    loadSavedCredentials();

    // Listener لحالات الأوث (للإيميل ولجوجل/فيسبوك/أبل)
    _authSub = supabase.auth.onAuthStateChange.listen((data) async {
      final event = data.event;
      final session = data.session;

      if (event == AuthChangeEvent.signedIn && session != null) {
        // نضمن وجود صف للمستخدم في جدول users
        await _ensureUserRow();

        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _authSub?.cancel();
    super.dispose();
  }

  /// التأكد من وجود صف للمستخدم في جدول users
  Future<void> _ensureUserRow() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      await supabase.from('users').upsert({
        'user_id': user.id, // نفس id بتاع auth.users
        'email': user.email,
        'name':
        user.userMetadata?['full_name'] ?? user.email?.split('@').first,
        // لو عندك أعمدة أخرى (church, phone_number, profile_image_url ...) زوّدها هنا
        // 'church': null,
        // 'phone_number': null,
        // 'profile_image_url': null,
      });
    } catch (e) {
      debugPrint('Error upserting user row: $e');
    }
  }

  Future<void> loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('savedEmail');
    final savedPassword = prefs.getString('savedPassword');
    final savedRememberMe = prefs.getBool('rememberMe') ?? false;

    if (savedRememberMe) {
      emailController.text = savedEmail ?? '';
      passwordController.text = savedPassword ?? '';
      rememberMe = true;
      setState(() {});
    }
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

  Future<void> loginUser() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (!email.contains('@')) {
      showSnackBar('من فضلك أدخل بريدًا إلكترونيًا صحيحًا');
      return;
    }
    if (password.isEmpty) {
      showSnackBar('من فضلك أدخل كلمة المرور');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        final prefs = await SharedPreferences.getInstance();
        if (rememberMe) {
          await prefs.setString('savedEmail', email);
          await prefs.setString('savedPassword', password);
          await prefs.setBool('rememberMe', true);
        } else {
          await prefs.remove('savedEmail');
          await prefs.remove('savedPassword');
          await prefs.setBool('rememberMe', false);
        }

        // التنقل بيتم من خلال onAuthStateChange
      }
    } on AuthException catch (e) {
      showSnackBar(e.message);
    } catch (_) {
      showSnackBar('يوجد خطأ ما');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // تسجيل الدخول بواسطة جوجل عبر Supabase OAuth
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
      // onAuthStateChange هيكمل الباقي
    } on AuthException catch (e) {
      showSnackBar('خطأ في جوجل: ${e.message}');
    } catch (_) {
      showSnackBar('حصل خطأ أثناء تسجيل الدخول بجوجل');
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  // تسجيل الدخول بواسطة فيسبوك عبر Supabase OAuth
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
      // onAuthStateChange فوق هيشوف signedIn ويكمل upsert + التنقل
    } on AuthException catch (e) {
      showSnackBar('خطأ في فيسبوك: ${e.message}');
    } catch (_) {
      showSnackBar('حصل خطأ أثناء تسجيل الدخول بفيسبوك');
    } finally {
      if (mounted) setState(() => _facebookLoading = false);
    }
  }

  // ✅ تسجيل الدخول بواسطة Apple عبر Supabase OAuth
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
      // onAuthStateChange هو اللي هيكمل بعد الرجوع من أبل
    } on AuthException catch (e) {
      showSnackBar('خطأ في تسجيل الدخول بأبل: ${e.message}');
    } catch (_) {
      showSnackBar('حصل خطأ أثناء تسجيل الدخول بأبل');
    } finally {
      if (mounted) setState(() => _appleLoading = false);
    }
  }

  Future<void> resetPassword() async {
    final email = emailController.text.trim();

    if (!email.contains('@')) {
      showSnackBar('من فضلك أدخل البريد الإلكتروني لاستعادة كلمة المرور');
      return;
    }

    try {
      await supabase.auth.resetPasswordForEmail(
        email,
        redirectTo: 'https://tofolayb.com/KetharaApp/reset-password.html',
      );
      showSnackBar(
        'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني',
        color: Colors.green,
      );
    } catch (_) {
      showSnackBar('حدث خطأ أثناء إرسال رابط إعادة التعيين');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "تسجيل دخول",
          style: TextStyles.semiBold.copyWith(
            fontSize: 20,
            color: ColorManagers.kWhite,
          ),
        ),
        centerTitle: true,
        backgroundColor: ColorManagers.kBlue,
      ),
      backgroundColor: ColorManagers.kWhite,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 10),
              Lottie.asset(
                'assets/images/logo_kids.json',
                height: 150,
                width: 150,
              ),
              Text(
                "اهلا بك \n فى تطبيق كورال قيثارة كيدز\n لجنة الطفولة - أسقفية الشباب",
                textAlign: TextAlign.center,
                style: TextStyles.semiBold.copyWith(
                  fontSize: 20,
                  color: ColorManagers.kBlack,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CustomTextField(
                  labelName: 'البريد الإلكتروني',
                  controller: emailController,
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CustomTextField(
                  labelName: 'كلمة المرور',
                  isPassword: true,
                  controller: passwordController,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: rememberMe,
                          onChanged: (value) {
                            setState(() {
                              rememberMe = value ?? false;
                            });
                          },
                          activeColor: ColorManagers.kRed,
                        ),
                        Text(
                          'تذكرني',
                          style: TextStyles.regular.copyWith(
                            color: ColorManagers.kBlack,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: resetPassword,
                      child: Text(
                        'هل نسيت كلمة المرور؟',
                        style: TextStyles.regular.copyWith(
                          color: ColorManagers.kBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.7,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : loginUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManagers.kRed,
                      padding: const EdgeInsets.symmetric(vertical: 16),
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
                      'تسجيل الدخول',
                      style: TextStyles.bold.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.of(context)
                      .pushReplacementNamed('/kRegisterScreen');
                },
                child: const Text(
                  'إنشاء حساب جديد',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: ColorManagers.kRed,
                  ),
                ),
              ),
              const SizedBox(height: 5),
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
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SocialButton(
                    assetPath: 'assets/images/google-color-svgrepo-com.png',
                    onTap: _googleLoading ? null : _signInWithGoogle,
                  ),
                  // SocialButton(
                  //   assetPath: 'assets/images/facebook-svgrepo-com.png',
                  //   onTap: _facebookLoading ? null : _signInWithFacebook,
                  // ),
                  SocialButton(
                    assetPath: 'assets/images/apple-svgrepo-com.png',
                    onTap: _appleLoading ? null : _signInWithApple,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}