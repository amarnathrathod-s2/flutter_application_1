import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CompleteProfileSetup extends StatefulWidget {
  const CompleteProfileSetup({Key? key}) : super(key: key);

  @override
  State<CompleteProfileSetup> createState() => _CompleteProfileSetupState();
}

class _CompleteProfileSetupState extends State<CompleteProfileSetup> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 3;

  // Form Controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _stageNameController = TextEditingController();
  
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
            const Text('After creating your avatar, you\'ll get a GLB URL. Come back here to save it!'),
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
                const SnackBar(content: Text('URL copied to clipboard!')),
              );
            },
            child: const Text('Copy URL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showAvatarUrlDialog();
            },
            child: const Text('I Have Avatar URL'),
          ),
        ],
      ),
    );
  }

  void _showAvatarUrlDialog() {
    final urlController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Avatar URL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Paste your Ready Player Me avatar GLB URL:'),
            const SizedBox(height: 10),
            TextField(
              controller: urlController,
              decoration: const InputDecoration(
                hintText: 'https://networking-1i9tqv.readyplayer.me/avatar-id.glb',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (urlController.text.isNotEmpty) {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('user_avatar_url', urlController.text);
                setState(() {
                  _avatarUrl = urlController.text;
                  _hasAvatar = true;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Avatar saved successfully!')),
                );
              }
            },
            child: const Text('Save Avatar'),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '🎭 Create Your 3D Avatar',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          const Text(
            'Get your personalized 3D Bitmoji-style avatar',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 40),
          
          // Avatar Display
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
          const SizedBox(height: 20),
          Text(
            _hasAvatar ? 'Tap to edit your 3D avatar' : 'Tap to create your 3D avatar',
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 40),
          
          if (_hasAvatar)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade600),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Great! Your 3D avatar is ready. You can continue to the next step.',
                      style: TextStyle(color: Colors.green),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '👋 Basic Information',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          const Text(
            'Tell us about yourself',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 40),
          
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
          TextField(
            controller: _stageNameController,
            decoration: const InputDecoration(
              labelText: 'Stage Name (Optional)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.badge),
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
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '🎉 Profile Complete!',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          const Text(
            'Review your information',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 40),
          
          // Avatar Preview
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.deepPurple, width: 3),
              gradient: _hasAvatar 
                ? LinearGradient(
                    colors: [Colors.deepPurple.shade300, Colors.deepPurple.shade600],
                  )
                : null,
              color: _hasAvatar ? null : Colors.grey[200],
            ),
            child: _hasAvatar
              ? const Icon(Icons.face, size: 40, color: Colors.white)
              : const Icon(Icons.person, size: 40, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          
          // Profile Summary
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryRow('Name', '${_firstNameController.text} ${_lastNameController.text}'),
                if (_stageNameController.text.isNotEmpty)
                  _buildSummaryRow('Stage Name', _stageNameController.text),
                if (_selectedGender != null)
                  _buildSummaryRow('Gender', _selectedGender!),
                _buildSummaryRow('3D Avatar', _hasAvatar ? 'Created ✓' : 'Not created'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeProfile();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return true; // Avatar is optional
      case 1:
        return _firstNameController.text.isNotEmpty && 
               _lastNameController.text.isNotEmpty && 
               _selectedGender != null;
      case 2:
        return true;
      default:
        return false;
    }
  }

  void _completeProfile() {
    final profileData = {
      'firstName': _firstNameController.text,
      'lastName': _lastNameController.text,
      'stageName': _stageNameController.text,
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
      body: Column(
        children: [
          // Progress Indicator
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: List.generate(_totalSteps, (index) {
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: index < _totalSteps - 1 ? 8 : 0),
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: index <= _currentStep
                          ? Colors.deepPurple
                          : Colors.grey.shade300,
                    ),
                  ),
                );
              }),
            ),
          ),
          
          // Page Content
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentStep = index),
              children: [
                _buildAvatarStep(),
                _buildBasicInfoStep(),
                _buildReviewStep(),
              ],
            ),
          ),
          
          // Navigation Buttons
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _previousStep,
                      child: const Text('Previous'),
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _canProceed() ? _nextStep : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      _currentStep == _totalSteps - 1 ? 'Complete Profile' : 'Next',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}