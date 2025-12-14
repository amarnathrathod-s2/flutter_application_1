import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/avatar_service.dart';
import '../widgets/avatar_display.dart';

class HomePage extends StatefulWidget {
  final Map<String, dynamic>? profileData;

  const HomePage({Key? key, this.profileData}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _avatarUrl;
  String _userName = 'User';
  bool _hasAvatar = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final savedAvatar = await AvatarService.loadAvatarUrl();
    setState(() {
      _avatarUrl = savedAvatar ?? widget.profileData?['avatarUrl'];
      _hasAvatar = _avatarUrl != null;
      if (widget.profileData != null) {
        _userName = '${widget.profileData!['firstName']} ${widget.profileData!['lastName']}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Center(
              child: Column(
                children: [
                  // 3D Avatar Display (Snapchat Bitmoji Style)
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/profile');
                    },
                    child: AvatarDisplay(avatarUrl: _avatarUrl, size: 150),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Welcome, $_userName!',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _hasAvatar 
                      ? 'Your 3D Bitmoji avatar is ready! 🎭'
                      : 'Tap avatar to create your 3D Bitmoji',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildFeatureCard(
                    'Edit Avatar',
                    Icons.face,
                    Colors.blue,
                    () => Navigator.pushNamed(context, '/profile'),
                  ),
                  _buildFeatureCard(
                    'Profile',
                    Icons.person,
                    Colors.green,
                    () => Navigator.pushNamed(context, '/profile'),
                  ),
                  _buildFeatureCard(
                    'Friends',
                    Icons.people,
                    Colors.orange,
                    () {},
                  ),
                  _buildFeatureCard(
                    'Chat',
                    Icons.chat,
                    Colors.purple,
                    () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}