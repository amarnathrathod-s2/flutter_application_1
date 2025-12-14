// lib/screens/home_page.dart

import 'package:flutter/material.dart';
// provider is not used in this file
import 'dart:ui';
import 'package:video_player/video_player.dart';

// Avatar imports ⭐
// import 'package:model_viewer_plus/model_viewer_plus.dart';
// import 'package:shared_preferences/shared_preferences.dart';
import '../services/avatar_service.dart';
import '../widgets/avatar_display.dart';

import '../game/logic/game_lobby.dart';
// account_screen.dart is not referenced here; removing unused import
// add_money_screen, wallet_screen, notification_screen imports removed (unused)
import '../utils/user_session.dart';
import 'self_exploaration_screen.dart';

// NEW CHAT SYSTEM
import '../Chat/supabase_chat_service.dart';
// chat_list_screen.dart is not referenced here; removing unused import
import 'profile_setup_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedTabIndex = 0;

  // TODO -: Needs to be dynamics
  int _selectedPlayers = 2;
  String? userName = UserSession().userName;

  late List<Widget> _tabs;

  // Video controller
  late VideoPlayerController _videoController;
  bool _isVideoInitialized = false;

  // Supabase chat
  final SupabaseChatService _chatService = SupabaseChatService();

  // ⭐ Avatar URL
  String? avatarUrl;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
    _loadAvatar(); // ⭐ Load saved avatar
  }

  // ⭐ Load avatar URL from SharedPreferences
  void _loadAvatar() async {
    final url = await AvatarService.loadAvatarUrl();
    setState(() => avatarUrl = url);
  }

  void _initializeVideo() async {
    _videoController = VideoPlayerController.asset('assets/videos/home_background_1.mp4')
      ..initialize().then((_) {
        setState(() {
          _isVideoInitialized = true;
        });
        _videoController.play();
        _videoController.setLooping(true);
        _videoController.setVolume(0);
      }).catchError((error) {
        debugPrint('Error initializing video: $error');
      });
  }

  @override
  void dispose() {
    _videoController.dispose();
    _chatService.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    // If the Account tab is tapped, open the profile setup page so user can edit profile/avatar.
    if (index == 3) {
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const ProfileSetupPage()))
          .then((result) async {
        // If an avatar URL was returned, update immediately; otherwise reload from storage.
        if (result is String && result.isNotEmpty) {
          setState(() => avatarUrl = result);
        } else {
          final url = await AvatarService.loadAvatarUrl();
          if (mounted) setState(() => avatarUrl = url);
        }
      });
      return;
    }

    setState(() => _selectedTabIndex = index);
  }

  // Navigation helpers removed (not referenced). Tabs manage navigation.

  @override
  Widget build(BuildContext context) {
    _tabs = [
      // ----------------------------------------------------------
      // ⭐ TAB 1: HOME (unchanged)
      // ----------------------------------------------------------
      Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Home Page",
                style: TextStyle(fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              ),
              const SizedBox(height: 20),
              const Text("Select number of players",
                  style: TextStyle(color: Colors.black)),
              const SizedBox(height: 10),
              DropdownButton<int>(
                value: _selectedPlayers,
                items: const [
                  DropdownMenuItem(value: 2, child: Text("2 Players")),
                  DropdownMenuItem(value: 3, child: Text("3 Players")),
                  DropdownMenuItem(value: 4, child: Text("4 Players")),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPlayers = value);
                  }
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  final playerId = UserSession().userId;
                  if (playerId == null || playerId.isEmpty) {
                    // Show a clear dialog offering to go to Profile / Login
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Login required'),
                        content: const Text('You need to be logged in to join a game. Would you like to complete your profile or continue as a guest?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                          TextButton(onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileSetupPage()));
                          }, child: const Text('Complete profile')),
                          TextButton(onPressed: () {
                            Navigator.pop(ctx);
                            // Continue as guest - generate a temporary id and proceed
                            final guestId = 'guest_${DateTime.now().millisecondsSinceEpoch}';
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => GameLobby(playerId: guestId)));
                          }, child: const Text('Continue as guest')),
                        ],
                      ),
                    );
                    return;
                  }

                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GameLobby(playerId: playerId),
                    ),
                  );
                },
                child: const Text("Test your tides (WebSocket)"),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),

      // ⭐ TAB 2: Self Exploration Screen (unchanged)
      SelfExplorationScreen(playerId: UserSession().userId ?? ''),

      // ⭐ TAB 3: Subscription (unchanged)
      Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.card_membership,
                size: 80,
                color: Color(0xFFFF6B9D),
              ),
              const SizedBox(height: 20),
              const Text(
                "Subscription",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Manage your subscription plan",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),

      // ----------------------------------------------------------
      // ⭐ TAB 4: ACCOUNT — SHOW 3D AVATAR HERE
      // ----------------------------------------------------------
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("My Avatar", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),

            const SizedBox(height: 20),

            avatarUrl == null
                ? const Text("No avatar yet.\nGo to Profile Setup.", textAlign: TextAlign.center)
                : Column(
                    children: [
                      AvatarDisplay(avatarUrl: avatarUrl, size: 300),
                    ],
                  ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navigate to RPM builder again (ProfileSetupPage handles this)
                _onTabSelected(3);
              },
              child: const Text("Edit Avatar"),
            )
          ],
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.deepPurple,
      appBar: AppBar(
        title: const Text("App Header"),
      ),
      body: Stack(
        children: [
          if (_isVideoInitialized)
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController.value.size.width,
                  height: _videoController.value.size.height,
                  child: VideoPlayer(_videoController),
                ),
              ),
            ),

          if (_isVideoInitialized)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(color: Colors.deepPurple.withOpacity(0.4)),
              ),
            ),

          _tabs[_selectedTabIndex],
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTabIndex,
        onTap: _onTabSelected,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: "Refer"),
          BottomNavigationBarItem(icon: Icon(Icons.card_membership), label: "Subscription"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
        ],
      ),
    );
  }
}
