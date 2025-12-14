import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;

import '../services/avatar_service.dart';
import '../widgets/avatar_display.dart';
import '../widgets/avatar_creator.dart';

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({Key? key}) : super(key: key);

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 8;

  // Animation Controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _avatarController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Form Controllers
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _stageNameController = TextEditingController();
  
  // Profile Data
  DateTime? _selectedDate;
  String? _selectedGender;
  String? _preferredPartnerGender;
  String? _sexuality;
  String? _location;
  String? _bodyType;
  String? _height;
  String? _hairColor;
  String? _eyeColor;
  String? _personalityType;
  String? _loveLanguage;
  String? _relationshipStatus;
  List<String> _hobbies = [];
  String? _adventureLevel;
  String? _avatarUrl;
  bool _isGeneratingAvatar = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadSavedData();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _avatarController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();
  }

  void _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _firstNameController.text = prefs.getString('firstName') ?? '';
      _lastNameController.text = prefs.getString('lastName') ?? '';
      _selectedGender = prefs.getString('gender');
      _avatarUrl = prefs.getString('user_avatar_url');
    });
  }

  // Automatic Avatar Generation (Snapchat Style)
  Future<void> _generateAvatarAutomatically() async {
    if (_firstNameController.text.isEmpty || _selectedGender == null) return;

    setState(() {
      _isGeneratingAvatar = true;
    });

    _avatarController.repeat();

    try {
      final profileData = {
        'firstName': _firstNameController.text,
        'gender': _selectedGender,
        'hairColor': _hairColor,
      };

      final result = await AvatarService.generateAvatar(profileData);

      setState(() {
        _avatarUrl = result.url;
        _isGeneratingAvatar = false;
      });

      if (result.fallback) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Automatic avatar creation is not available — a default avatar was used.'),
          action: SnackBarAction(label: 'Edit', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AvatarCreator(onAvatarCreated: (u) => setState(() => _avatarUrl = u))))),
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎭 Your 3D avatar has been created automatically!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isGeneratingAvatar = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Avatar generation failed: $e')));
    } finally {
      _avatarController.stop();
      _avatarController.reset();
    }
  }

  String _generateAvatarId() {
    // Generate unique avatar ID based on user data
    final name = _firstNameController.text.toLowerCase();
    final gender = _selectedGender?.toLowerCase() ?? 'other';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = math.Random().nextInt(10000);
    
    return '${name}_${gender}_${timestamp}_$random';
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _saveProfile();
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

  void _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final prefs = await SharedPreferences.getInstance();
    
    // Save all profile data
    await prefs.setString('firstName', _firstNameController.text);
    await prefs.setString('lastName', _lastNameController.text);
    await prefs.setString('stageName', _stageNameController.text);
    if (_selectedGender != null) await prefs.setString('gender', _selectedGender!);
    if (_sexuality != null) await prefs.setString('sexuality', _sexuality!);
    if (_personalityType != null) await prefs.setString('personalityType', _personalityType!);
    if (_loveLanguage != null) await prefs.setString('loveLanguage', _loveLanguage!);

    // Auto-generate avatar if not exists
    if (_avatarUrl == null) {
      await _generateAvatarAutomatically();
    }

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _stageNameController.dispose();
    _pageController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Profile Setup'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Progress Indicator
            _buildProgressIndicator(),
            
            // Page Content
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentStep = index),
                children: [
                  _buildBasicInfoStep(),
                  _buildGenderStep(),
                  _buildPhysicalStep(),
                  _buildPersonalityStep(),
                  _buildRelationshipStep(),
                  _buildHobbiesStep(),
                  _buildPreferencesStep(),
                  _buildReviewStep(),
                ],
              ),
            ),
            
            // Navigation Buttons
            _buildNavigationButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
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
          const SizedBox(height: 8),
          Text(
            'Step ${_currentStep + 1} of $_totalSteps',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Avatar Section with Auto-Generation
          _buildAvatarSection(),
          const SizedBox(height: 40),
          
          const Text(
            '👋 Basic Information',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          
          TextFormField(
            controller: _firstNameController,
            decoration: const InputDecoration(
              labelText: 'First Name *',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
            validator: (value) => value?.isEmpty == true ? 'Required' : null,
            onChanged: (_) => _generateAvatarAutomatically(),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _lastNameController,
            decoration: const InputDecoration(
              labelText: 'Last Name *',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
            validator: (value) => value?.isEmpty == true ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _stageNameController,
            decoration: const InputDecoration(
              labelText: 'Stage Name (Optional)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.badge),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _avatarController,
          builder: (context, child) {
            return Transform.rotate(
              angle: _isGeneratingAvatar ? _avatarController.value * 2 * math.pi : 0,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _isGeneratingAvatar ? Colors.orange : Colors.deepPurple,
                    width: 4,
                  ),
                  gradient: _avatarUrl != null
                    ? LinearGradient(
                        colors: [
                          Colors.deepPurple.shade300,
                          Colors.deepPurple.shade600,
                          Colors.pink.shade400,
                        ],
                      )
                    : _isGeneratingAvatar
                      ? LinearGradient(
                          colors: [
                            Colors.orange.shade300,
                            Colors.pink.shade300,
                            Colors.purple.shade300,
                          ],
                        )
                      : null,
                  color: _avatarUrl == null && !_isGeneratingAvatar ? Colors.grey[200] : null,
                  boxShadow: [
                    BoxShadow(
                      color: (_isGeneratingAvatar ? Colors.orange : Colors.deepPurple).withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: _isGeneratingAvatar
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_awesome, size: 40, color: Colors.white),
                        Text(
                          'Creating...',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    )
                  : _avatarUrl != null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.face, size: 40, color: Colors.white),
                          Text(
                            '3D Bitmoji',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      )
                    : const Icon(Icons.person_add, size: 40, color: Colors.grey),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          _isGeneratingAvatar
            ? 'Creating your 3D Bitmoji avatar...'
            : _avatarUrl != null
              ? 'Your 3D Bitmoji is ready!'
              : 'Fill your info to auto-create 3D avatar',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
            fontWeight: _isGeneratingAvatar ? FontWeight.bold : FontWeight.normal,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildGenderStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '💫 Identity & Preferences',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          
          _buildSelector(
            'Gender Identity',
            ['Male', 'Female', 'Non-binary', 'Other'],
            _selectedGender,
            (value) {
              setState(() => _selectedGender = value);
              _generateAvatarAutomatically();
            },
          ),
          const SizedBox(height: 20),
          _buildSelector(
            'Sexuality',
            ['Straight', 'Gay', 'Lesbian', 'Bisexual', 'Pansexual', 'Other'],
            _sexuality,
            (value) => setState(() => _sexuality = value),
          ),
        ],
      ),
    );
  }

  Widget _buildPhysicalStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '✨ Physical Attributes',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          
          _buildSelector(
            'Body Type',
            ['Slim', 'Athletic', 'Average', 'Curvy', 'Muscular'],
            _bodyType,
            (value) => setState(() => _bodyType = value),
          ),
          const SizedBox(height: 20),
          _buildSelector(
            'Hair Color',
            ['Black', 'Brown', 'Blonde', 'Red', 'Gray', 'Other'],
            _hairColor,
            (value) => setState(() => _hairColor = value),
          ),
          const SizedBox(height: 20),
          _buildSelector(
            'Eye Color',
            ['Brown', 'Blue', 'Green', 'Hazel', 'Gray', 'Other'],
            _eyeColor,
            (value) => setState(() => _eyeColor = value),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalityStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '🎭 Personality',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          
          _buildSelector(
            'Personality Type',
            ['Introvert', 'Extrovert', 'Ambivert'],
            _personalityType,
            (value) => setState(() => _personalityType = value),
          ),
          const SizedBox(height: 20),
          _buildSelector(
            'Love Language',
            ['Words of Affirmation', 'Acts of Service', 'Receiving Gifts', 'Quality Time', 'Physical Touch'],
            _loveLanguage,
            (value) => setState(() => _loveLanguage = value),
          ),
        ],
      ),
    );
  }

  Widget _buildRelationshipStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '💕 Relationship',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          
          _buildSelector(
            'Relationship Status',
            ['Single', 'In a Relationship', 'Married', 'It\'s Complicated'],
            _relationshipStatus,
            (value) => setState(() => _relationshipStatus = value),
          ),
        ],
      ),
    );
  }

  Widget _buildHobbiesStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '🎨 Hobbies & Interests',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          
          _buildMultiSelector(
            'Select your hobbies',
            ['Reading', 'Sports', 'Music', 'Travel', 'Cooking', 'Gaming', 'Art', 'Dancing'],
            _hobbies,
            (values) => setState(() => _hobbies = values),
          ),
          const SizedBox(height: 20),
          _buildSelector(
            'Adventure Level',
            ['Homebody', 'Occasional Explorer', 'Adventure Seeker', 'Thrill Junkie'],
            _adventureLevel,
            (value) => setState(() => _adventureLevel = value),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesStep() {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            '⚙️ Preferences',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 30),
          Text(
            'Additional preferences can be set later in settings.',
            style: TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            '🎉 Profile Complete!',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          
          // Avatar Preview
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.deepPurple, width: 3),
              gradient: _avatarUrl != null
                ? LinearGradient(
                    colors: [Colors.deepPurple.shade300, Colors.deepPurple.shade600],
                  )
                : null,
              color: _avatarUrl == null ? Colors.grey[200] : null,
            ),
            child: _avatarUrl != null
              ? const Icon(Icons.face, size: 40, color: Colors.white)
              : const Icon(Icons.person, size: 40, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          
          Text(
            '${_firstNameController.text} ${_lastNameController.text}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          if (_selectedGender != null)
            Text(_selectedGender!, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 20),
          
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
                    'Your 3D Bitmoji avatar will be automatically created based on your profile!',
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

  Widget _buildSelector(String title, List<String> options, String? selectedValue, Function(String) onSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selectedValue == option;
            return GestureDetector(
              onTap: () => onSelected(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.deepPurple : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMultiSelector(String title, List<String> options, List<String> selectedValues, Function(List<String>) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selectedValues.contains(option);
            return GestureDetector(
              onTap: () {
                final newValues = List<String>.from(selectedValues);
                if (isSelected) {
                  newValues.remove(option);
                } else {
                  newValues.add(option);
                }
                onChanged(newValues);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.deepPurple : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected)
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(Icons.check, size: 16, color: Colors.white),
                      ),
                    Text(
                      option,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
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
              onPressed: _nextStep,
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
    );
  }
}