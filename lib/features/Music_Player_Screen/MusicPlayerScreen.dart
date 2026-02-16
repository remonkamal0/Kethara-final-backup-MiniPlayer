import 'package:flutter/material.dart';

class MusicPlayerScreen extends StatefulWidget {
  @override
  State<MusicPlayerScreen> createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen> {
  final DraggableScrollableController _draggableController =
      DraggableScrollableController();

  void _openLyricsSheet() {
    _draggableController.animateTo(
      0.7, // maxChildSize
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Main content
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Icon(Icons.arrow_back),
                    ),
                    Text("Now Playing", style: TextStyle(fontSize: 16)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Icon(Icons.more_vert),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 20),
                const Text("Hello Summer",
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text("Fergus Douchebag",
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),
                Icon(Icons.favorite_border),

                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.open_in_full),
                    SizedBox(width: 20),
                    Icon(Icons.skip_previous),
                    SizedBox(width: 20),
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.redAccent,
                      child: Icon(Icons.pause, color: Colors.white, size: 30),
                    ),
                    SizedBox(width: 20),
                    Icon(Icons.skip_next),
                    SizedBox(width: 20),
                    Icon(Icons.repeat),
                  ],
                ),
                const SizedBox(height: 20),
                Slider(
                  value: 163,
                  min: 0,
                  max: 207,
                  onChanged: (_) {},
                  activeColor: Colors.redAccent,
                  inactiveColor: Colors.grey[300],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text("2:43", style: TextStyle(color: Colors.grey)),
                      Text("3:27", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // 👇 GestureDetector هنا علشان تفتح السطور
                GestureDetector(
                  onTap: _openLyricsSheet,
                  child: Column(
                    children: const [
                      Icon(Icons.keyboard_arrow_up),
                      Text("Swipe up for lyric",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Draggable Lyrics Sheet
          DraggableScrollableSheet(
            controller: _draggableController,
            initialChildSize: 0.05,
            minChildSize: 0.05,
            maxChildSize: 0.7,
            builder: (_, controller) => Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              padding: const EdgeInsets.all(16),
              child: ListView(
                controller: controller,
                children: const [
                  Center(child: Icon(Icons.horizontal_rule, size: 40)),
                  Text("Lyrics",
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  SizedBox(height: 12),
                  Text(
                    "Hello summer, you're finally here\n"
                    "Warm breeze and skies so clear\n"
                    "Dancing waves and sunlight beams\n"
                    "Feels like I'm living in my dreams...",
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
