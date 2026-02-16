import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> registerUser({
  required String name,
  required String email,
  required String password,
  required String church,
  required String phoneNumber,
}) async {
  try {
    final supabase = Supabase.instance.client;

    // ✅ إنشاء الحساب في auth
    final authResponse = await supabase.auth.signUp(
      email: email,
      password: password,
    );

    final userId = authResponse.user?.id;
    if (userId == null) {
      throw Exception('User not created');
    }

    // ✅ إضافة المستخدم لجدول users (بدون birth_date)
    await supabase.from('users').insert({
      'user_id': userId,
      'email': email,
      'name': name,
      'church': church,
      'phone_number': phoneNumber,
    });

    print("✅ User registered in both auth and users table.");
  } on AuthException catch (e) {
    print('❌ Auth Error: ${e.message}');
  } catch (e) {
    print('❌ Error: $e');
  }
}
