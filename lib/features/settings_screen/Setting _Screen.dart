import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/color_managers.dart';
import '../../core/constants/routes_managers.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  File? _pickedImage;
  final user = Supabase.instance.client.auth.currentUser;

  @override
  void initState() {
    super.initState();
    _loadLocalImage();
  }

  Future<void> _loadLocalImage() async {
    final directory = await getApplicationDocumentsDirectory();
    final imagePath = File('${directory.path}/profile_image.png');
    if (await imagePath.exists()) {
      setState(() {
        _pickedImage = imagePath;
      });
    }
  }

  void showAboutDialogBox() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('عن التطبيق'),
        content: const Text(
            'تطبيق خاص بفريق قيثارة كيدز تحت رعاية نيافة الحبر الجليل الانبا موسى اسقف عام الشباب '),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          )
        ],
      ),
    );
  }

  void showPrivacyDialogBox() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('سياسة الخصوصية'),
        content: const Text(
          'نحن نحترم خصوصيتك ولن نشارك بياناتك مع أي جهة خارجية. جميع المعلومات تُستخدم لتحسين تجربة المستخدم فقط.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          )
        ],
      ),
    );
  }

  Future<void> callPhoneNumber(String number) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  Future<void> logoutUser() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد تسجيل الخروج'),
        content: const Text('هل أنت متأكد أنك تريد تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'تسجيل الخروج',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await Supabase.instance.client.auth.signOut();

      if (mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil(RoutesName.kLogin, (route) => false);
      }
    }
  }

  // ------------------- زر حذف الحساب -------------------
  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الحساب'),
        content: const Text(
          'هل أنت متأكد أنك تريد حذف حسابك نهائيًا؟\nلن تتمكن من استرجاع بياناتك مرة أخرى.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('لا'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'نعم، حذف الحساب',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final supabase = Supabase.instance.client;
    final currentUser = supabase.auth.currentUser;

    if (currentUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يوجد مستخدم مسجّل حاليًا.')),
      );
      return;
    }

    try {
      // مهم: تأكد إن user_id في جدول users = auth.uid()
      final userId = currentUser.id;

      // ده كفاية، والكاسكيد هيشيل favorite_tracks و track_plays لوحده
      final res = await supabase
          .from('users')
          .delete()
          .eq('user_id', userId);

      // بس عشان نطمن في اللوج
      // ignore: avoid_print
      print('Deleted user row: $res');

      await supabase.auth.signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حذف الحساب بنجاح.')),
      );

      Navigator.of(context)
          .pushNamedAndRemoveUntil(RoutesName.kLogin, (route) => false);
    } catch (e, stack) {
      // ignore: avoid_print
      print('Delete account error: $e');
      print(stack);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء حذف الحساب: $e'),
        ),
      );
    }
  }


  // -----------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: ColorManagers.kBlue,
        title: const Text(
          'الإعدادات',
          style: TextStyle(
            color: ColorManagers.kWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          children: [
            const SizedBox(height: 30),
            _buildCard(Icons.info_outline, 'عن التطبيق', showAboutDialogBox),
            _buildCard(Icons.privacy_tip, 'سياسة الخصوصية', showPrivacyDialogBox),
            _buildCard(
                Icons.email, 'اتصل بنا', () => callPhoneNumber('+201278114417')),
            _buildCard(
              Icons.logout,
              'تسجيل الخروج',
              logoutUser,
              iconColor: ColorManagers.kRed,
              textColor: ColorManagers.kRed,
            ),

            // === زر حذف الحساب الجديد ===
            _buildCard(
              Icons.delete_forever,
              'حذف الحساب',
                  () => _deleteAccount(),
              iconColor: ColorManagers.kRed,
              textColor: ColorManagers.kRed,
            ),
            // ==============================

            const SizedBox(height: 30),
            Center(
              child: InkWell(
                onTap: () => callPhoneNumber('+201225791019'),
                child: const Text(
                  'Developed by Remon Kamal',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(IconData icon, String title, VoidCallback onTap,
      {Color? iconColor, Color? textColor}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F0FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor ?? Colors.black),
        title: Text(title, style: TextStyle(color: textColor ?? Colors.black)),
        onTap: onTap,
      ),
    );
  }
}

