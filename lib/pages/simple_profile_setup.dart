import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SimpleProfileSetup extends StatefulWidget {
  const SimpleProfileSetup({Key? key}) : super(key: key);

  @override
  State<SimpleProfileSetup> createState() => _SimpleProfileSetupState();
}

class _SimpleProfileSetupState extends State<SimpleProfileSetup> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  String? _selectedGender;
  String? _avatarUrl;
  bool _hasAvatar = false;

  @override
  void initState() {
    super.initState();
    _loadSavedAvatar();
  }

  void _loadSavedAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    final savedAvatar = prefs.getString('user_avatar_url');
    if (savedAvatar != null) {
      setState(() {
        _avatarUrl = savedAvatar;
        _hasAvatar = true;
      });
    }
  }

  void _createAvatar() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Your 3D Avatar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.face, size: 80, color: Colors.deepPurple),
            const SizedBox(height: 20),
            const Text('Ready Player Me Studio'),
            const SizedBox(height: 10),
            SelectableText(
              'https://networking-1i9tqv.readyplayer.me/avatar',
              style: const TextStyle(
                color: Colors.blue,
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 20),
            const Text('Create your avatar, then paste the GLB URL below:'),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Paste avatar GLB URL here',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                if (value.isNotEmpty) {
                  _saveAvatar(value);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(
                text: 'https://networking-1i9tqv.readyplayer.me/avatar'
              ));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('URL copied! Create avatar and come back')),
              );
            },
            child: const Text('Copy URL'),
          ),
        ],
      ),
    );
  }

  void _saveAvatar(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_avatar_url', url);
    setState(() {
      _avatarUrl = url;
      _hasAvatar = true;
    });
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('3D Avatar saved successfully!')),
    );
  }

  void _completeProfile() {
    if (_firstNameController.text.isEmpty || _lastNameController.text.isEmpty || _selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final profileData = {
      'firstName': _firstNameController.text,
      'lastName': _lastNameController.text,
      'gender': _selectedGender,
      'avatarUrl': _avatarUrl,
      'hasAvatar': _hasAvatar,
    };

    Navigator.pushReplacementNamed(context, '/home', arguments: profileData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Setup'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              '🎭 Create Your Profile',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            
            // 3D Avatar Section
            GestureDetector(
              onTap: _createAvatar,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.deepPurple, width: 4),
                  gradient: _hasAvatar 
                    ? LinearGradient(
                        colors: [Colors.deepPurple.shade300, Colors.deepPurple.shade600],
                      )
                    : null,
                  color: _hasAvatar ? null : Colors.grey[200],
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: _hasAvatar
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.face, size: 60, color: Colors.white),
                        const Text(
                          '3D Avatar',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : const Icon(Icons.person_add, size: 60, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _hasAvatar ? 'Tap to edit your 3D Bitmoji avatar' : 'Tap to create your 3D Bitmoji avatar',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            
            // Basic Info
            TextField(
              controller: _firstNameController,
              decoration: const InputDecoration(
                labelText: 'First Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _lastNameController,
              decoration: const InputDecoration(
                labelText: 'Last Name *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedGender,
              decoration: const InputDecoration(
                labelText: 'Gender *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.wc),
              ),
              items: ['Male', 'Female', 'Non-binary', 'Other'].map((gender) {
                return DropdownMenuItem(value: gender, child: Text(gender));
              }).toList(),
              onChanged: (value) => setState(() => _selectedGender = value),
            ),
            const SizedBox(height: 40),
            
            // Complete Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _completeProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Complete Profile & Go to Home',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}