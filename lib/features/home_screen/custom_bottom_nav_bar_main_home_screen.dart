import 'package:flutter/material.dart';
import 'package:kethara_kids/features/home_screen/Home_Screen.dart';
import '../albums_screen/Albums_Screen.dart';
import '../favorites_screen/Favorites_Screen.dart';
import '../settings_screen/Setting _Screen.dart';
import '../tracks_screen/Tracks_Screen.dart';
import '../../core/constants/color_managers.dart';
import '../../core/widgets/mini_player_simple.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 2;

  final List<Widget> _pages = [
    AlbumsScreen(),
    TracksScreen(),
    Home(),
    FavoritesScreen(),
    SettingScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManagers.kWhite,
      resizeToAvoidBottomInset: false,
      extendBody: true, // عشان الزر يقطع البوتوم بار
      body: _pages[_selectedIndex],
      floatingActionButton: Container(
        height: 70,
        width: 70,
        margin: const EdgeInsets.only(top: 10),
        child: FloatingActionButton(
          onPressed: () => _onItemTapped(2),
          backgroundColor: ColorManagers.kRed,
          elevation: 8, // يخليه يطلع بشادو خفيف
          shape: const CircleBorder(),
          child: const Icon(Icons.home, color: ColorManagers.kWhite, size: 30),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        color: ColorManagers.kWhite,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BottomAppBar(
                shape: const CircularNotchedRectangle(),
                notchMargin: 10.0,
                color: ColorManagers.kWhite,
                elevation: 8,
                shadowColor: Colors.black.withOpacity(0.15),
                child: SizedBox(
                  height: 65,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildTabItem(icon: Icons.album, label: 'الألبومات', index: 0),
                      _buildTabItem(icon: Icons.music_note, label: 'الترانيم', index: 1),
                      const SizedBox(width: 70), // مكان الزر العائم
                      _buildTabItem(icon: Icons.favorite, label: 'المفضلة', index: 3),
                      _buildTabItem(icon: Icons.settings, label: 'الإعدادات', index: 4),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: MiniPlayerSimple(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? ColorManagers.kRed
                  : ColorManagers.kBlack.withOpacity(0.5),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? ColorManagers.kRed
                    : ColorManagers.kBlack.withOpacity(0.5),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
