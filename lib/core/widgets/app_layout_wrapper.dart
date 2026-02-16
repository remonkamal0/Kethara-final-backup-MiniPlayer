import 'package:flutter/material.dart';
import 'mini_player.dart';

class AppLayoutWrapper extends StatelessWidget {
  final Widget child;
  final bool showMiniPlayer;
  final Widget? bottomNavigationBar;

  const AppLayoutWrapper({
    super.key,
    required this.child,
    this.showMiniPlayer = true,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: child),
          if (showMiniPlayer) const MiniPlayer(),
        ],
      ),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
