import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:math' as math;

// Services
import '../services/avatar_service.dart';
import '../widgets/avatar_creator.dart';
import '../services/avatar_mapper.dart';

// You'll need to import your existing utils
// import '../utils/user_session.dart';
// import '../utils/ludo_app_constants.dart';

const String BACKEND_URL = 'https://your-backend-url.com';

// Main Profile Setup Page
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
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Form Controllers
  final _formKey = GlobalKey<FormState>();

  // Basic Info Controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _stageNameController = TextEditingController();
  DateTime? _selectedDate;
  File? _profileImage;
  File? _avatarImage;

  // Gender & Sexuality
  String? _selectedGender;
  String? _preferredPartnerGender;
  String? _sexuality;
  String? _location;

  // Physical & Sensory
  String? _bodyType;
  String? _height;
  String? _hairColor;
  String? _eyeColor;
  String? _preferredAttire;
  List<String> _physicalSensitivities = [];
  String? _scentPreference;
  String? _fitnessLevel;

  // Personality
  String? _personalityType;
  String? _loveLanguage;
  String? _emotionalBoundaries;
  String? _humorStyle;
  String? _confidenceLevel;
  List<String> _romanticIdeals = [];

  // Relationship Context
  String? _relationshipStatus;
  String? _relationshipDuration;
  String? _intimacyFrequency;
  String? _communicationStyle;
  List<String> _sharedGoals = [];

  // Preferences & Boundaries
  List<String> _fantasiesToExplore = [];
  List<String> _turnOns = [];
  List<String> _turnOffs = [];
  String? _intensityPreference;
  List<String> _hardLimits = [];
  String? _safeWord;

  // Communication & Conflict
  String? _conflictResolutionStyle;
  String? _checkInFrequency;
  List<String> _nonVerbalCues = [];
  List<String> _languagesSpoken = [];

  // Time & Energy
  String? _peakEnergyTime;
  String? _bestIntimacyWindow;
  String? _stressIndicator;
  String? _workLifeBalance;

  // Lifestyle
  List<String> _hobbies = [];
  String? _musicPreference;
  String? _adventureLevel;
  String? _sessionLength;

  // Profile Completion
  double _profileCompletion = 0.0;

  // Generated avatar preview URL
  String? _generatedAvatarUrl;

  // For validation
  List<String> _missingRequiredFields = [];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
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

    // Load any previously generated avatar url for preview
    AvatarService.loadAvatarUrl().then((url) {
      if (mounted) {
        setState(() {
          _generatedAvatarUrl = url;
        });
      }
    });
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
    super.dispose();
  }

  void _calculateCompletion() {
    double completion = 0.0;
    if (_firstNameController.text.isNotEmpty && _lastNameController.text.isNotEmpty) completion += 10;
    if (_stageNameController.text.isNotEmpty) completion += 5;
    if (_selectedDate != null) completion += 5;
    if (_selectedGender != null) completion += 5;
    if (_sexuality != null) completion += 5;
    if (_preferredPartnerGender != null) completion += 5;
    if (_hardLimits.isNotEmpty) completion += 10;
    if (_personalityType != null) completion += 5;
    if (_loveLanguage != null) completion += 5;
    if (_confidenceLevel != null) completion += 5;
    if (_relationshipStatus != null) completion += 10;
    if (_sharedGoals.isNotEmpty) completion += 10;
    if (_hobbies.isNotEmpty) completion += 10;
    if (_adventureLevel != null) completion += 10;

    setState(() {
      _profileCompletion = completion;
    });
  }

  // Placeholder methods - implement these with your actual backend logic
  bool _validateRequiredFields() {
    _missingRequiredFields.clear();
    if (_firstNameController.text.isEmpty) _missingRequiredFields.add('First Name');
    if (_lastNameController.text.isEmpty) _missingRequiredFields.add('Last Name');
    if (_selectedGender == null) _missingRequiredFields.add('Gender');
    return _missingRequiredFields.isEmpty;
  }

  void _showValidationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Missing Required Fields'),
        content: Text('Please fill in: ${_missingRequiredFields.join(', ')}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _prepareProfileData() {
    return {
      'firstName': _firstNameController.text,
      'middleName': _middleNameController.text.isEmpty ? null : _middleNameController.text,
      'lastName': _lastNameController.text,
      'stageName': _stageNameController.text.isEmpty ? null : _stageNameController.text,
      'dateOfBirth': _selectedDate?.toIso8601String(),
      'location': _location,
      'gender': _selectedGender,
      'preferredPartnerGender': _preferredPartnerGender,
      'sexuality': _sexuality,
      'loveLanguage': _loveLanguage,
      'personalityType': _personalityType,
      'relationshipStatus': _relationshipStatus,
      'hobbies': _hobbies,
      // Add all other fields
    };
  }

  Future<Map<String, dynamic>> _sendProfileToBackend({required Map<String, dynamic> profileData}) async {
    // Implement your actual API call here
    await Future.delayed(const Duration(seconds: 2)); // Simulate network call
    return {'success': true, 'data': profileData};
  }

  void _handleSaveSuccess(dynamic data) {
    // After profile is saved to backend, generate and persist avatar model
    () async {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

        try {
        final profile = data as Map<String, dynamic>;
        // Include some of the optional fields we collect
        profile['hairColor'] = profile['hairColor'] ?? _hairColor;
        profile['eyeColor'] = profile['eyeColor'] ?? _eyeColor;
        profile['bodyType'] = profile['bodyType'] ?? _bodyType;
        profile['personalityType'] = profile['personalityType'] ?? _personalityType;
        profile['confidenceLevel'] = profile['confidenceLevel'] ?? _confidenceLevel;

        final params = AvatarMapper.mapFromProfile(profile);
        final result = await AvatarService.generateAvatar(params);

        if (mounted) {
          setState(() {
            _generatedAvatarUrl = result.url;
          });
        }

        if (result.fallback && mounted) {
          final msg = result.reason != null
              ? 'Automatic avatar creation is not available (${result.reason}) — using a default 3D avatar.'
              : 'Automatic avatar creation is not available — using a default 3D avatar.';

          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(msg),
            action: SnackBarAction(label: 'Edit', onPressed: _openAvatarCreator),
            duration: const Duration(seconds: 6),
          ));
        }
      } catch (e) {
        // show error and still navigate home. Try a deterministic fallback
        // so the user still has an avatar if the remote call fails.
        if (mounted) {
          final fallback = AvatarService.selectFallbackGlb(AvatarMapper.mapFromProfile(data as Map<String, dynamic>));
          setState(() {
            _generatedAvatarUrl = fallback;
          });
          await AvatarService.saveAvatarUrl(fallback);

          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Avatar creation failed: $e — a default avatar was used.'),
            action: SnackBarAction(label: 'Edit', onPressed: _openAvatarCreator),
            duration: const Duration(seconds: 6),
          ));
        }
      } finally {
        // Close the progress dialog
        if (Navigator.of(context).canPop()) Navigator.of(context).pop();

        // Return to caller (Home) with the generated avatar URL so the Home screen can update
        try {
          Navigator.of(context).pop(_generatedAvatarUrl);
        } catch (_) {
          // If pop fails (no previous route), navigate to home as fallback
          Navigator.pushReplacementNamed(context, '/home');
        }
      }
    }();
  }

  void _handleSaveError(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(error),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _saveProfile() async {
    if (!_validateRequiredFields()) {
      _showValidationDialog();
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    try {
      Map<String, dynamic> profileData = _prepareProfileData();
      final result = await _sendProfileToBackend(profileData: profileData);
      Navigator.of(context).pop();

      if (result['success']) {
        _handleSaveSuccess(result['data']);
      } else {
        _handleSaveError(result['error'] ?? 'Unknown error occurred');
      }
    } catch (e) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      _handleSaveError('An unexpected error occurred: $e');
    }
  }

  void _openAvatarCreator() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AvatarCreator(onAvatarCreated: (String url) {
        setState(() {
          _generatedAvatarUrl = url;
        });
      }),
    ));
  }

  Future<void> _pickImage(bool isProfile) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        if (isProfile) {
          _profileImage = File(image.path);
        } else {
          _avatarImage = File(image.path);
        }
      });
    }
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_totalSteps, (index) {
              final isActive = index == _currentStep;
              final isCompleted = index < _currentStep;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index < _totalSteps - 1 ? 8 : 0),
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: isCompleted || isActive
                        ? Theme.of(context).primaryColor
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
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== INTERACTIVE STEP BUILDERS ====================

  Widget _buildBasicInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '👋 Let\'s start with the basics',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Tell us about yourself',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 32),

            // Interactive Image Pickers with Animation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAnimatedImagePicker('Profile Photo', _profileImage, true),
                _buildAnimatedImagePicker('Avatar', _avatarImage, false),
              ],
            ),
            const SizedBox(height: 32),

            // Name fields with floating labels
            _buildFloatingTextField(
              controller: _firstNameController,
              label: 'First Name',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            _buildFloatingTextField(
              controller: _middleNameController,
              label: 'Middle Name (Optional)',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            _buildFloatingTextField(
              controller: _lastNameController,
              label: 'Last Name',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            _buildFloatingTextField(
              controller: _stageNameController,
              label: 'Stage Name / Nickname (Optional)',
              icon: Icons.badge_outlined,
            ),
            const SizedBox(height: 24),

            // Interactive Date Picker
            _buildInteractiveDatePicker(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedImagePicker(String label, File? image, bool isProfile) {
    return GestureDetector(
      onTap: () => _pickImage(isProfile),
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 0.8, end: 1.0),
        duration: const Duration(milliseconds: 300),
        builder: (context, double scale, child) {
          return Transform.scale(
            scale: scale,
            child: Column(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).primaryColor.withOpacity(0.1),
                        Theme.of(context).primaryColor.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(60),
                    border: Border.all(
                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: image != null
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(57),
                    child: Image.file(image, fit: BoxFit.cover),
                  )
                      : Icon(
                    isProfile ? Icons.camera_alt : Icons.face,
                    size: 50,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFloatingTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      onChanged: (_) => _calculateCompletion(),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  Widget _buildInteractiveDatePicker() {
    return GestureDetector(
      onTap: () => _selectDate(context),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.1),
              Theme.of(context).primaryColor.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.cake_outlined, color: Theme.of(context).primaryColor, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Date of Birth',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedDate != null
                        ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                        : 'Tap to select',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _selectedDate != null ? Colors.black : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey.shade400, size: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now().subtract(const Duration(days: 6570)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _calculateCompletion();
    }
  }

  Widget _buildGenderSexualityStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '💫 Express Yourself',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Help us understand you better',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 32),

          _buildInteractiveSelector(
            title: 'I identify as',
            icon: '👤',
            options: ['Male', 'Female', 'Non-Binary', 'Other', 'Prefer not to say'],
            selectedValue: _selectedGender,
            onSelected: (value) {
              setState(() => _selectedGender = value);
              _calculateCompletion();
            },
          ),
          const SizedBox(height: 24),

          _buildInteractiveSelector(
            title: 'Looking for',
            icon: '💕',
            options: ['Men', 'Women', 'Everyone', 'Other'],
            selectedValue: _preferredPartnerGender,
            onSelected: (value) {
              setState(() => _preferredPartnerGender = value);
              _calculateCompletion();
            },
          ),
          const SizedBox(height: 24),

          _buildInteractiveSelector(
            title: 'My sexuality',
            icon: '🌈',
            options: ['Straight', 'Gay', 'Lesbian', 'Bisexual', 'Pansexual', 'Asexual', 'Questioning', 'Other'],
            selectedValue: _sexuality,
            onSelected: (value) {
              setState(() => _sexuality = value);
              _calculateCompletion();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveSelector({
    required String title,
    required String icon,
    required List<String> options,
    required String? selectedValue,
    required Function(String) onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: options.map((option) {
            final isSelected = selectedValue == option;
            return GestureDetector(
              onTap: () => onSelected(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withOpacity(0.8),
                    ],
                  )
                      : null,
                  color: isSelected ? null : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Colors.grey.shade300,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                    BoxShadow(
                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                      : null,
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPhysicalSensoryStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '✨ Physical Presence',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Share your unique features',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 32),

          _buildInteractiveSelector(
            title: 'Body Type',
            icon: '💪',
            options: ['Slim', 'Athletic', 'Average', 'Curvy', 'Muscular', 'Plus Size'],
            selectedValue: _bodyType,
            onSelected: (value) {
              setState(() => _bodyType = value);
              _calculateCompletion();
            },
          ),
          const SizedBox(height: 24),

          _buildInteractiveSelector(
            title: 'Fitness Level',
            icon: '🏃',
            options: ['Sedentary', 'Lightly Active', 'Moderately Active', 'Very Active', 'Athlete'],
            selectedValue: _fitnessLevel,
            onSelected: (value) {
              setState(() => _fitnessLevel = value);
              _calculateCompletion();
            },
          ),
          const SizedBox(height: 24),

          _buildMultiSelectChips(
            title: 'Physical Sensitivities',
            icon: '🤚',
            options: ['Light Touch', 'Firm Touch', 'Temperature', 'Texture', 'Pressure', 'Ticklish'],
            selectedValues: _physicalSensitivities,
            onChanged: (values) {
              setState(() => _physicalSensitivities = values);
              _calculateCompletion();
            },
          ),
        ],
      ),
    );
  }

  // ==================== LOVE LANGUAGE CARD SWIPER ====================

  Widget _buildPersonalityStep() {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '💝 Your Love Language',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Swipe to choose your primary love language',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 32),

              // TINDER-STYLE CARD SWIPER
              _buildLoveLanguageCardSwiper(),

              const SizedBox(height: 32),

              // SPIN THE WHEEL - Personality Type
              const Text(
                '🎭 Spin to Select Your Personality',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Rotate the wheel to choose',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
              SpinWheel(
                options: ['Introvert', 'Extrovert', 'Ambivert'],
                selectedValue: _personalityType,
                onSelected: (value) {
                  setState(() => _personalityType = value);
                  _calculateCompletion();
                },
                colors: [Colors.purple, Colors.blue, Colors.green],
              ),
              const SizedBox(height: 32),

              // SPIN THE WHEEL - Humor Style
              const Text(
                '😄 What\'s Your Humor Style?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Rotate the wheel to choose',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
              SpinWheel(
                options: ['Witty', 'Sarcastic', 'Silly', 'Dry', 'Dark', 'Playful'],
                selectedValue: _humorStyle,
                onSelected: (value) {
                  setState(() => _humorStyle = value);
                  _calculateCompletion();
                },
                colors: [
                  Colors.orange,
                  Colors.red,
                  Colors.yellow,
                  Colors.brown,
                  Colors.grey,
                  Colors.pink,
                ],
              ),
              const SizedBox(height: 32),

              // SPIN THE WHEEL - Confidence Level
              const Text(
                '⭐ Your Confidence Level',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Rotate the wheel to choose',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
              SpinWheel(
                options: ['Shy', 'Moderate', 'Confident', 'Very Confident'],
                selectedValue: _confidenceLevel,
                onSelected: (value) {
                  setState(() => _confidenceLevel = value);
                  _calculateCompletion();
                },
                colors: [
                  Colors.lightBlue,
                  Colors.blue,
                  Colors.indigo,
                  Colors.deepPurple,
                ],
              ),
              const SizedBox(height: 24),

              // DRAG AND DROP PUZZLE - Romantic Ideals
              const Text(
                '💖 Build Your Romance Puzzle',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Drag the pieces that matter to you',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
              PuzzlePieceDragDrop(
                title: 'Romantic Ideals',
                options: ['Spontaneity', 'Planning', 'Adventure', 'Comfort', 'Passion', 'Stability'],
                selectedValues: _romanticIdeals,
                onChanged: (values) {
                  setState(() => _romanticIdeals = values);
                  _calculateCompletion();
                },
                colors: [
                  Colors.pink.shade300,
                  Colors.purple.shade300,
                  Colors.orange.shade300,
                  Colors.blue.shade300,
                  Colors.red.shade300,
                  Colors.teal.shade300,
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoveLanguageCardSwiper() {
    final loveLanguages = [
      {
        'name': 'Words of Affirmation',
        'icon': '💬',
        'description': 'Verbal compliments and expressions of appreciation',
        'color': Colors.pink,
      },
      {
        'name': 'Acts of Service',
        'icon': '🤝',
        'description': 'Actions that make life easier and show care',
        'color': Colors.blue,
      },
      {
        'name': 'Receiving Gifts',
        'icon': '🎁',
        'description': 'Thoughtful symbols of love and consideration',
        'color': Colors.purple,
      },
      {
        'name': 'Quality Time',
        'icon': '⏰',
        'description': 'Undivided attention and meaningful presence',
        'color': Colors.orange,
      },
      {
        'name': 'Physical Touch',
        'icon': '🤗',
        'description': 'Affection through physical connection',
        'color': Colors.red,
      },
    ];

    return SizedBox(
      height: 420,
      child: LoveLanguageSwiper(
        loveLanguages: loveLanguages,
        onLanguageSelected: (language) {
          setState(() {
            _loveLanguage = language;
          });
          _calculateCompletion();
        },
        currentSelection: _loveLanguage,
      ),
    );
  }

  Widget _buildMultiSelectChips({
    required String title,
    required String icon,
    required List<String> options,
    required List<String> selectedValues,
    required Function(List<String>) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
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
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withOpacity(0.8),
                    ],
                  )
                      : null,
                  color: isSelected ? null : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Colors.grey.shade300,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected)
                      const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Icon(Icons.check, size: 16, color: Colors.white),
                      ),
                    Text(
                      option,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 14,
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

  Widget _buildRelationshipStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '💑 Relationship Goals',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'What are you looking for?',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 32),

          // DRAG AND DROP PUZZLE - Relationship Status
          const Text(
            '❤️ Complete Your Status Puzzle',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Drag your current status into the frame',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          PuzzlePieceDragDropSingle(
            options: ['Single', 'In a Relationship', 'Married', 'Complicated', 'Open Relationship'],
            selectedValue: _relationshipStatus,
            onSelected: (value) {
              setState(() => _relationshipStatus = value);
              _calculateCompletion();
            },
            colors: [
              Colors.blue.shade400,
              Colors.pink.shade400,
              Colors.purple.shade400,
              Colors.orange.shade400,
              Colors.teal.shade400,
            ],
          ),
          const SizedBox(height: 32),

          // STORY-BASED SCENARIOS
          const Text(
            '💬 Your Communication Journey',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Let\'s discover your style through scenarios',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),

          StoryScenarioSelector(
            currentCommunicationStyle: _communicationStyle,
            currentConflictStyle: _conflictResolutionStyle,
            currentCheckInFrequency: _checkInFrequency,
            onCommunicationStyleSelected: (value) {
              setState(() => _communicationStyle = value);
              _calculateCompletion();
            },
            onConflictStyleSelected: (value) {
              setState(() => _conflictResolutionStyle = value);
              _calculateCompletion();
            },
            onCheckInFrequencySelected: (value) {
              setState(() => _checkInFrequency = value);
              _calculateCompletion();
            },
          ),

          const SizedBox(height: 32),

          // DRAG AND DROP PUZZLE - Shared Goals
          const Text(
            '🎯 Build Your Goals Puzzle',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Drag the goals that matter to you',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          PuzzlePieceDragDrop(
            title: 'Shared Goals',
            options: ['Long-term Commitment', 'Casual Dating', 'Friendship', 'Adventure', 'Growth', 'Fun'],
            selectedValues: _sharedGoals,
            onChanged: (values) {
              setState(() => _sharedGoals = values);
              _calculateCompletion();
            },
            colors: [
              Colors.deepPurple.shade300,
              Colors.lightBlue.shade300,
              Colors.yellow.shade300,
              Colors.green.shade300,
              Colors.indigo.shade300,
              Colors.amber.shade300,
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesBoundariesStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🛡️ Your Boundaries',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Setting healthy boundaries',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 32),

          _buildInteractiveSelector(
            title: 'Intensity Preference',
            icon: '🔥',
            options: ['Gentle', 'Moderate', 'Intense', 'Varies'],
            selectedValue: _intensityPreference,
            onSelected: (value) {
              setState(() => _intensityPreference = value);
              _calculateCompletion();
            },
          ),
          const SizedBox(height: 24),

          _buildMultiSelectChips(
            title: 'Turn Ons',
            icon: '✨',
            options: ['Romance', 'Humor', 'Intelligence', 'Confidence', 'Kindness', 'Spontaneity'],
            selectedValues: _turnOns,
            onChanged: (values) {
              setState(() => _turnOns = values);
              _calculateCompletion();
            },
          ),
          const SizedBox(height: 24),

          _buildMultiSelectChips(
            title: 'Turn Offs',
            icon: '🚫',
            options: ['Dishonesty', 'Arrogance', 'Negativity', 'Disrespect', 'Laziness', 'Drama'],
            selectedValues: _turnOffs,
            onChanged: (values) {
              setState(() => _turnOffs = values);
              _calculateCompletion();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLifestyleStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🌟 Your Lifestyle',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'How do you like to spend your time?',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 32),

          _buildInteractiveSelector(
            title: 'Adventure Level',
            icon: '🎢',
            options: ['Homebody', 'Occasional Explorer', 'Adventure Seeker', 'Thrill Junkie'],
            selectedValue: _adventureLevel,
            onSelected: (value) {
              setState(() => _adventureLevel = value);
              _calculateCompletion();
            },
          ),
          const SizedBox(height: 24),

          _buildInteractiveSelector(
            title: 'Music Preference',
            icon: '🎵',
            options: ['Pop', 'Rock', 'Jazz', 'Classical', 'Hip Hop', 'Electronic', 'Country', 'Everything'],
            selectedValue: _musicPreference,
            onSelected: (value) {
              setState(() => _musicPreference = value);
              _calculateCompletion();
            },
          ),
          const SizedBox(height: 24),

          _buildMultiSelectChips(
            title: 'Hobbies & Interests',
            icon: '🎨',
            options: ['Reading', 'Sports', 'Cooking', 'Travel', 'Gaming', 'Art', 'Music', 'Movies'],
            selectedValues: _hobbies,
            onChanged: (values) {
              setState(() => _hobbies = values);
              _calculateCompletion();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🎉 Almost There!',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Review your profile',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),

          // Completion Progress
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor.withOpacity(0.1),
                  Theme.of(context).primaryColor.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Profile Completion',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${_profileCompletion.toInt()}%',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _profileCompletion / 100,
                    minHeight: 12,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _buildReviewSection('Basic Info', [
            if (_firstNameController.text.isNotEmpty)
              'Name: ${_firstNameController.text} ${_lastNameController.text}',
            if (_stageNameController.text.isNotEmpty)
              'Also known as: ${_stageNameController.text}',
            if (_selectedDate != null)
              'Born: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
          ]),

          _buildReviewSection('Identity', [
            if (_selectedGender != null) 'Gender: $_selectedGender',
            if (_sexuality != null) 'Sexuality: $_sexuality',
            if (_preferredPartnerGender != null) 'Looking for: $_preferredPartnerGender',
          ]),

          _buildReviewSection('Personality', [
            if (_loveLanguage != null) 'Love Language: $_loveLanguage',
            if (_personalityType != null) 'Type: $_personalityType',
            if (_confidenceLevel != null) 'Confidence: $_confidenceLevel',
          ]),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.lock_outline, color: Colors.blue.shade700),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Your data is encrypted and never shared without permission',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewSection(String title, List<String> items) {
    if (items.isEmpty || items.every((item) => item.isEmpty)) return Container();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 16,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          )),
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
      setState(() {
        _currentStep++;
      });
      _fadeController.reset();
      _fadeController.forward();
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
      setState(() {
        _currentStep--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Create Your Profile',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: const Text('Skip Profile Setup?'),
                  content: const Text(
                    'You can always complete your profile later, but you\'ll have limited access to features.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Continue Setup'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushReplacementNamed(context, '/home');
                      },
                      child: Text(
                        'Skip',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Skip', style: TextStyle(color: Colors.black)),
          ),
          const SizedBox(width: 8),
          // Edit/Create Avatar action
          TextButton(
            onPressed: () {
              _openAvatarCreator();
            },
            child: const Text('Edit Avatar', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildBasicInfoStep(),
                _buildGenderSexualityStep(),
                _buildPhysicalSensoryStep(),
                _buildPersonalityStep(),
                _buildRelationshipStep(),
                _buildPreferencesBoundariesStep(),
                _buildLifestyleStep(),
                _buildReviewStep(),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _previousStep,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Previous'),
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      _currentStep < _totalSteps - 1 ? 'Next' : 'Save Profile',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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

// ==================== STORY-BASED SCENARIO SELECTOR ====================

class StoryScenarioSelector extends StatefulWidget {
  final String? currentCommunicationStyle;
  final String? currentConflictStyle;
  final String? currentCheckInFrequency;
  final Function(String) onCommunicationStyleSelected;
  final Function(String) onConflictStyleSelected;
  final Function(String) onCheckInFrequencySelected;

  const StoryScenarioSelector({
    Key? key,
    required this.currentCommunicationStyle,
    required this.currentConflictStyle,
    required this.currentCheckInFrequency,
    required this.onCommunicationStyleSelected,
    required this.onConflictStyleSelected,
    required this.onCheckInFrequencySelected,
  }) : super(key: key);

  @override
  State<StoryScenarioSelector> createState() => _StoryScenarioSelectorState();
}

class _StoryScenarioSelectorState extends State<StoryScenarioSelector> {
  int _currentScenario = 0;
  final Map<String, String> _userChoices = {};
  bool _showSummary = false;

  final List<Map<String, dynamic>> _scenarios = [
    {
      'id': 'conflict',
      'title': 'The Forgotten Birthday',
      'emoji': '🎂',
      'situation': 'Your partner completely forgot your birthday. No call, no text, no cake.',
      'character': '😟',
      'question': 'How do you respond?',
      'choices': [
        {
          'text': 'Tell them immediately how hurt you feel',
          'emotion': '😢',
          'value': 'Direct Confrontation',
          'type': 'conflictResolutionStyle',
        },
        {
          'text': 'Wait until they realize and bring it up calmly',
          'emotion': '😌',
          'value': 'Patient Discussion',
          'type': 'conflictResolutionStyle',
        },
        {
          'text': 'Drop hints and see if they figure it out',
          'emotion': '🤔',
          'value': 'Indirect Communication',
          'type': 'conflictResolutionStyle',
        },
        {
          'text': 'Let it go and mention it later if needed',
          'emotion': '😊',
          'value': 'Avoidance',
          'type': 'conflictResolutionStyle',
        },
      ],
    },
    {
      'id': 'communication',
      'title': 'The Surprise Plan',
      'emoji': '🎉',
      'situation': 'You want to share exciting news about plans for next weekend with your partner.',
      'character': '🌟',
      'question': 'What\'s your approach?',
      'choices': [
        {
          'text': 'Call them right away with all the details!',
          'emotion': '📞',
          'value': 'Direct',
          'type': 'communicationStyle',
        },
        {
          'text': 'Send a sweet message: "I have something exciting to tell you 💕"',
          'emotion': '💌',
          'value': 'Expressive',
          'type': 'communicationStyle',
        },
        {
          'text': 'Casually mention it when you see them next',
          'emotion': '😎',
          'value': 'Subtle',
          'type': 'communicationStyle',
        },
        {
          'text': 'Wait for the right moment in conversation',
          'emotion': '🤐',
          'value': 'Reserved',
          'type': 'communicationStyle',
        },
      ],
    },
    {
      'id': 'checkin',
      'title': 'Staying Connected',
      'emoji': '💬',
      'situation': 'You and your partner have been together for a while. Things are going well.',
      'character': '💑',
      'question': 'How often do you like to check in about the relationship?',
      'choices': [
        {
          'text': 'Daily - I like knowing we\'re on the same page',
          'emotion': '📅',
          'value': 'Daily',
          'type': 'checkInFrequency',
        },
        {
          'text': 'Weekly - A regular date night to connect',
          'emotion': '🗓️',
          'value': 'Weekly',
          'type': 'checkInFrequency',
        },
        {
          'text': 'Monthly - A deeper check-in when needed',
          'emotion': '📆',
          'value': 'Monthly',
          'type': 'checkInFrequency',
        },
        {
          'text': 'As needed - When something feels off',
          'emotion': '🎯',
          'value': 'As Needed',
          'type': 'checkInFrequency',
        },
      ],
    },
  ];

  void _selectChoice(Map<String, dynamic> choice) {
    final type = choice['type'] as String;
    final value = choice['value'] as String;

    setState(() {
      _userChoices[type] = value;
    });

    // Update parent widget
    if (type == 'conflictResolutionStyle') {
      widget.onConflictStyleSelected(value);
    } else if (type == 'communicationStyle') {
      widget.onCommunicationStyleSelected(value);
    } else if (type == 'checkInFrequency') {
      widget.onCheckInFrequencySelected(value);
    }

    // Move to next scenario or show summary
    Future.delayed(const Duration(milliseconds: 600), () {
      if (_currentScenario < _scenarios.length - 1) {
        setState(() {
          _currentScenario++;
        });
      } else {
        setState(() {
          _showSummary = true;
        });
      }
    });
  }

  String _getPersonalitySummary() {
    final conflict = _userChoices['conflictResolutionStyle'] ?? 'Unknown';
    final communication = _userChoices['communicationStyle'] ?? 'Unknown';
    final checkin = _userChoices['checkInFrequency'] ?? 'Unknown';

    // Generate a personality type based on choices
    if (communication == 'Direct' && conflict == 'Direct Confrontation') {
      return '🔥 Bold Communicator';
    } else if (communication == 'Expressive' && checkin == 'Daily') {
      return '💕 Warm Connector';
    } else if (communication == 'Subtle' && conflict == 'Indirect Communication') {
      return '🌙 Gentle Navigator';
    } else if (communication == 'Reserved' && conflict == 'Avoidance') {
      return '🧘 Peaceful Observer';
    } else if (conflict == 'Patient Discussion') {
      return '🌟 Calm Mediator';
    } else {
      return '🎭 Balanced Partner';
    }
  }

  String _getPersonalityDescription() {
    final personality = _getPersonalitySummary();

    final descriptions = {
      '🔥 Bold Communicator': 'You believe in honesty and directness. You face issues head-on and value clear, open communication.',
      '💕 Warm Connector': 'You\'re emotionally expressive and love staying connected. You prioritize emotional intimacy and regular check-ins.',
      '🌙 Gentle Navigator': 'You prefer subtle approaches and reading between the lines. You value harmony and gentle resolution.',
      '🧘 Peaceful Observer': 'You give space and time for things to unfold naturally. You believe in peaceful coexistence.',
      '🌟 Calm Mediator': 'You\'re patient and thoughtful in conflicts. You seek understanding before reacting.',
      '🎭 Balanced Partner': 'You adapt your approach based on the situation. You\'re flexible and considerate.',
    };

    return descriptions[personality] ?? 'You have a unique communication style!';
  }

  void _resetScenarios() {
    setState(() {
      _currentScenario = 0;
      _showSummary = false;
      _userChoices.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSummary) {
      return _buildSummaryCard();
    }

    final scenario = _scenarios[_currentScenario];

    return Column(
      children: [
        // Progress indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_scenarios.length, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: index == _currentScenario ? 32 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: index <= _currentScenario
                    ? Theme.of(context).primaryColor
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
        const SizedBox(height: 20),

        // Scenario Card
        _buildScenarioCard(scenario),
      ],
    );
  }

  Widget _buildScenarioCard(Map<String, dynamic> scenario) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.grey.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).primaryColor,
                  Theme.of(context).primaryColor.withOpacity(0.8),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Text(
                  scenario['emoji'] as String,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    scenario['title'] as String,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Comic Panel
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Character and situation
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.blue.shade200,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        scenario['character'] as String,
                        style: const TextStyle(fontSize: 48),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        scenario['situation'] as String,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: Colors.grey.shade800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Question
                Text(
                  scenario['question'] as String,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // Choices (Comic bubbles)
                ...(scenario['choices'] as List<Map<String, dynamic>>).map((choice) {
                  return _buildChoiceBubble(choice);
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceBubble(Map<String, dynamic> choice) {
    final isSelected = _userChoices[choice['type']] == choice['value'];

    return GestureDetector(
      onTap: () => _selectChoice(choice),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.grey.shade300,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? Theme.of(context).primaryColor.withOpacity(0.3)
                  : Colors.grey.shade200,
              blurRadius: isSelected ? 12 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Emotion
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.2) : Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  choice['emotion'] as String,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(height: 16),

            
            const SizedBox(width: 16),

            // Text
            Expanded(
              child: Text(
                choice['text'] as String,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : Colors.black87,
                  height: 1.4,
                ),
              ),
            ),

            // Check icon
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Colors.white,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final personality = _getPersonalitySummary();
    final description = _getPersonalityDescription();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).primaryColor.withOpacity(0.1),
            Theme.of(context).primaryColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Trophy/celebration icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).primaryColor.withOpacity(0.4),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(
              child: Text('🎉', style: TextStyle(fontSize: 40)),
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'Your Relationship Style',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            personality,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          Text(
            description,
            style: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Summary of choices
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryItem(
                  '💬 Communication',
                  _userChoices['communicationStyle'] ?? 'Not selected',
                ),
                const Divider(),
                _buildSummaryItem(
                  '🤝 Conflict Resolution',
                  _userChoices['conflictResolutionStyle'] ?? 'Not selected',
                ),
                const Divider(),
                _buildSummaryItem(
                  '📅 Check-in Frequency',
                  _userChoices['checkInFrequency'] ?? 'Not selected',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Retry button
          OutlinedButton.icon(
            onPressed: _resetScenarios,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Different Scenarios'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== DRAG AND DROP PUZZLE PIECES (MULTI-SELECT) ====================

class PuzzlePieceDragDrop extends StatefulWidget {
  final String title;
  final List<String> options;
  final List<String> selectedValues;
  final Function(List<String>) onChanged;
  final List<Color> colors;

  const PuzzlePieceDragDrop({
    Key? key,
    required this.title,
    required this.options,
    required this.selectedValues,
    required this.onChanged,
    required this.colors,
  }) : super(key: key);

  @override
  State<PuzzlePieceDragDrop> createState() => _PuzzlePieceDragDropState();
}

class _PuzzlePieceDragDropState extends State<PuzzlePieceDragDrop> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Drop Zone (Selected Area)
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 180),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).primaryColor.withOpacity(0.3),
              width: 3,
              style: BorderStyle.solid,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade300,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: DragTarget<String>(
            onWillAcceptWithDetails: (data) => !widget.selectedValues.contains(data.data),
            onAcceptWithDetails: (data) {
              final newValues = List<String>.from(widget.selectedValues);
              newValues.add(data.data);
              widget.onChanged(newValues);
            },
            builder: (context, candidateData, rejectedData) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.extension,
                        color: Theme.of(context).primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Your ${widget.title}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  widget.selectedValues.isEmpty
                      ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'Drag puzzle pieces here',
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  )
                      : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.selectedValues.map((value) {
                      final index = widget.options.indexOf(value);
                      final color = widget.colors[index % widget.colors.length];
                      return Draggable<String>(
                        data: value,
                        feedback: Material(
                          color: Colors.transparent,
                          child: _buildPuzzlePiece(value, color, true),
                        ),
                        childWhenDragging: Opacity(
                          opacity: 0.3,
                          child: _buildPuzzlePiece(value, color, false),
                        ),
                        onDragCompleted: () {
                          // Remove from selected when dragged out
                          final newValues = List<String>.from(widget.selectedValues);
                          newValues.remove(value);
                          widget.onChanged(newValues);
                        },
                        child: _buildPuzzlePiece(value, color, false),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // Available Pieces
        Text(
          'Available Pieces',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: widget.options.map((option) {
            if (widget.selectedValues.contains(option)) {
              // Show placeholder for selected items
              return _buildEmptyPuzzleSlot();
            }
            final index = widget.options.indexOf(option);
            final color = widget.colors[index % widget.colors.length];
            return Draggable<String>(
              data: option,
              feedback: Material(
                color: Colors.transparent,
                child: _buildPuzzlePiece(option, color, true),
              ),
              childWhenDragging: _buildEmptyPuzzleSlot(),
              child: _buildPuzzlePiece(option, color, false),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPuzzlePiece(String text, Color color, bool isDragging) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDragging ? color.withOpacity(0.6) : color.withOpacity(0.3),
            blurRadius: isDragging ? 20 : 8,
            spreadRadius: isDragging ? 3 : 0,
            offset: Offset(0, isDragging ? 8 : 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.extension,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPuzzleSlot() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade400,
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.extension_outlined,
            color: Colors.grey.shade400,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            'Empty',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== DRAG AND DROP PUZZLE PIECES (SINGLE SELECT) ====================

class PuzzlePieceDragDropSingle extends StatefulWidget {
  final List<String> options;
  final String? selectedValue;
  final Function(String) onSelected;
  final List<Color> colors;

  const PuzzlePieceDragDropSingle({
    Key? key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    required this.colors,
  }) : super(key: key);

  @override
  State<PuzzlePieceDragDropSingle> createState() => _PuzzlePieceDragDropSingleState();
}

class _PuzzlePieceDragDropSingleState extends State<PuzzlePieceDragDropSingle> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Drop Zone (Selected Area) - Picture Frame Style
        Container(
          width: double.infinity,
          height: 150,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.grey.shade200,
                Colors.grey.shade100,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).primaryColor.withOpacity(0.5),
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade400,
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: DragTarget<String>(
            onWillAcceptWithDetails: (data) => true,
            onAcceptWithDetails: (data) {
              widget.onSelected(data.data);
            },
            builder: (context, candidateData, rejectedData) {
              final isHovering = candidateData.isNotEmpty;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isHovering
                      ? Theme.of(context).primaryColor.withOpacity(0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  border: isHovering
                      ? Border.all(
                    color: Theme.of(context).primaryColor,
                    width: 2,
                    style: BorderStyle.solid,
                  )
                      : null,
                ),
                child: Center(
                  child: widget.selectedValue == null
                      ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.file_upload_outlined,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Drag your status here',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  )
                      : Draggable<String>(
                    data: widget.selectedValue!,
                    feedback: Material(
                      color: Colors.transparent,
                      child: _buildPuzzlePiece(
                        widget.selectedValue!,
                        widget.colors[widget.options.indexOf(widget.selectedValue!)],
                        true,
                      ),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.3,
                      child: _buildPuzzlePiece(
                        widget.selectedValue!,
                        widget.colors[widget.options.indexOf(widget.selectedValue!)],
                        false,
                      ),
                    ),
                    onDragCompleted: () {
                      // This will be handled by dropping to available pieces
                    },
                    child: _buildPuzzlePiece(
                      widget.selectedValue!,
                      widget.colors[widget.options.indexOf(widget.selectedValue!)],
                      false,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // Available Pieces
        Text(
          'Available Status Options',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: widget.options.map((option) {
            if (widget.selectedValue == option) {
              // Show placeholder for selected item
              return _buildEmptyPuzzleSlot();
            }
            final index = widget.options.indexOf(option);
            final color = widget.colors[index % widget.colors.length];
            return DragTarget<String>(
              onWillAcceptWithDetails: (data) => data.data == widget.selectedValue,
              onAcceptWithDetails: (data) {
                // Clear the selected value when dragged back
                widget.onSelected(option);
              },
              builder: (context, candidateData, rejectedData) {
                return Draggable<String>(
                  data: option,
                  feedback: Material(
                    color: Colors.transparent,
                    child: _buildPuzzlePiece(option, color, true),
                  ),
                  childWhenDragging: _buildEmptyPuzzleSlot(),
                  child: _buildPuzzlePiece(option, color, false),
                );
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPuzzlePiece(String text, Color color, bool isDragging) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDragging ? color.withOpacity(0.6) : color.withOpacity(0.4),
            blurRadius: isDragging ? 25 : 10,
            spreadRadius: isDragging ? 5 : 0,
            offset: Offset(0, isDragging ? 10 : 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.extension,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPuzzleSlot() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade400,
          width: 2,
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.extension_outlined,
            color: Colors.grey.shade400,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            'Empty Slot',
            style: TextStyle(
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== SPIN THE WHEEL WIDGET ====================

class SpinWheel extends StatefulWidget {
  final List<String> options;
  final String? selectedValue;
  final Function(String) onSelected;
  final List<Color> colors;

  const SpinWheel({
    Key? key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
    required this.colors,
  }) : super(key: key);

  @override
  State<SpinWheel> createState() => _SpinWheelState();
}

class _SpinWheelState extends State<SpinWheel> with SingleTickerProviderStateMixin {
  double _rotation = 0;
  double _lastRotation = 0;
  late AnimationController _snapController;
  late Animation<double> _snapAnimation;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    // Set initial rotation if there's a selected value
    if (widget.selectedValue != null) {
      final index = widget.options.indexOf(widget.selectedValue!);
      if (index != -1) {
        _rotation = _getTargetRotationForIndex(index);
        _lastRotation = _rotation;
      }
    }
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  double _getTargetRotationForIndex(int index) {
    final segmentAngle = 2 * math.pi / widget.options.length;
    // Rotate so the selected segment is at the top
    return -(index * segmentAngle);
  }

  int _getCurrentSegmentIndex() {
    // Normalize rotation to 0-2π
    final normalizedRotation = _rotation % (2 * math.pi);
    final adjustedRotation = normalizedRotation < 0
        ? normalizedRotation + (2 * math.pi)
        : normalizedRotation;

    final segmentAngle = 2 * math.pi / widget.options.length;
    // Calculate which segment is at the top (accounting for offset)
    final index = ((2 * math.pi - adjustedRotation + segmentAngle / 2) / segmentAngle).floor() % widget.options.length;
    return index;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _isDragging = true;
      final center = Offset(150, 150); // Center of the wheel (300x300)
      final touchPoint = details.localPosition;

      // Calculate angle from center to touch point
      final angle = math.atan2(
        touchPoint.dy - center.dy,
        touchPoint.dx - center.dx,
      );

      // Update rotation based on drag
      _rotation += details.delta.direction * 0.02;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    _isDragging = false;

    // Snap to nearest segment
    final currentIndex = _getCurrentSegmentIndex();
    final targetRotation = _getTargetRotationForIndex(currentIndex);

    _snapAnimation = Tween<double>(
      begin: _rotation,
      end: targetRotation,
    ).animate(CurvedAnimation(
      parent: _snapController,
      curve: Curves.easeOut,
    ))..addListener(() {
      setState(() {
        _rotation = _snapAnimation.value;
      });
    });

    _snapController.forward(from: 0).then((_) {
      _lastRotation = _rotation;
      // Notify parent of selection
      widget.onSelected(widget.options[currentIndex]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // The spinning wheel
            GestureDetector(
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Transform.rotate(
                  angle: _rotation,
                  child: CustomPaint(
                    size: const Size(300, 300),
                    painter: WheelPainter(
                      options: widget.options,
                      colors: widget.colors,
                    ),
                  ),
                ),
              ),
            ),

            // Center circle (non-rotating)
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.touch_app,
                size: 40,
                color: Colors.grey,
              ),
            ),

            // Top pointer indicator
            Positioned(
              top: -10,
              child: Container(
                width: 0,
                height: 0,
                decoration: const BoxDecoration(
                  border: Border(
                    left: BorderSide(width: 15, color: Colors.transparent),
                    right: BorderSide(width: 15, color: Colors.transparent),
                    bottom: BorderSide(width: 25, color: Colors.red),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Selected value display
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Theme.of(context).primaryColor.withOpacity(0.1),
                Theme.of(context).primaryColor.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).primaryColor.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle,
                color: Theme.of(context).primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                widget.options[_getCurrentSegmentIndex()],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Drag the wheel to rotate',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

// Custom painter for the wheel
class WheelPainter extends CustomPainter {
  final List<String> options;
  final List<Color> colors;

  WheelPainter({
    required this.options,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final segmentAngle = 2 * math.pi / options.length;

    for (int i = 0; i < options.length; i++) {
      final startAngle = i * segmentAngle - math.pi / 2;
      final sweepAngle = segmentAngle;

      // Draw segment
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      // Draw border
      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        true,
        borderPaint,
      );

      // Draw text
      final textAngle = startAngle + sweepAngle / 2;
      final textRadius = radius * 0.65;
      final textX = center.dx + textRadius * math.cos(textAngle);
      final textY = center.dy + textRadius * math.sin(textAngle);

      final textPainter = TextPainter(
        text: TextSpan(
          text: options[i],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();

      // Rotate text to be readable
      canvas.save();
      canvas.translate(textX, textY);
      canvas.rotate(textAngle + math.pi / 2);
      textPainter.paint(canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ==================== LOVE LANGUAGE CARD SWIPER WIDGET ====================

class LoveLanguageSwiper extends StatefulWidget {
  final List<Map<String, dynamic>> loveLanguages;
  final Function(String) onLanguageSelected;
  final String? currentSelection;

  const LoveLanguageSwiper({
    Key? key,
    required this.loveLanguages,
    required this.onLanguageSelected,
    this.currentSelection,
  }) : super(key: key);

  @override
  State<LoveLanguageSwiper> createState() => _LoveLanguageSwiperState();
}

class _LoveLanguageSwiperState extends State<LoveLanguageSwiper> with TickerProviderStateMixin {
  int _currentIndex = 0;
  double _dragX = 0;
  double _dragY = 0;
  bool _isDragging = false;
  late AnimationController _resetController;
  late Animation<double> _resetAnimation;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _resetAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOut),
    )..addListener(() {
      setState(() {
        _dragX *= _resetAnimation.value;
        _dragY *= _resetAnimation.value;
      });
    });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragX += details.delta.dx;
      _dragY += details.delta.dy;
      _isDragging = true;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    _isDragging = false;

    if (_dragX.abs() > 100) {
      // Swiped right - like
      if (_dragX > 0) {
        _selectCard();
      } else {
        // Swiped left - skip
        _nextCard();
      }
    } else {
      // Reset position
      _resetController.forward(from: 0);
    }
  }

  void _selectCard() {
    final language = widget.loveLanguages[_currentIndex]['name'] as String;
    widget.onLanguageSelected(language);

    // Animate out and move to next
    setState(() {
      _dragX = 500;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _nextCard();
      }
    });
  }

  void _nextCard() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % widget.loveLanguages.length;
      _dragX = 0;
      _dragY = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Instructions
        if (_currentIndex == 0 && _dragX == 0)
          Positioned(
            bottom: 0,
            child: Column(
              children: [
                Text(
                  '👈 Swipe left to skip',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '👉 Swipe right to select',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

        // Back card (next in stack)
        if (_currentIndex < widget.loveLanguages.length - 1)
          Transform.scale(
            scale: 0.9,
            child: Opacity(
              opacity: 0.5,
              child: _buildCard(widget.loveLanguages[_currentIndex + 1], false),
            ),
          ),

        // Current card
        GestureDetector(
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          child: Transform.translate(
            offset: Offset(_dragX, _dragY),
            child: Transform.rotate(
              angle: _dragX / 1000,
              child: _buildCard(widget.loveLanguages[_currentIndex], true),
            ),
          ),
        ),

        // Action buttons
        Positioned(
          bottom: 20,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildActionButton(
                icon: Icons.close,
                color: Colors.red,
                onTap: _nextCard,
              ),
              const SizedBox(width: 40),
              _buildActionButton(
                icon: Icons.favorite,
                color: Colors.green,
                onTap: _selectCard,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard(Map<String, dynamic> language, bool isTop) {
    final isSelected = widget.currentSelection == language['name'];

    return Container(
      width: 320,
      height: 380,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            (language['color'] as Color).withOpacity(0.8),
            (language['color'] as Color),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: (language['color'] as Color).withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Selected checkmark
          if (isSelected)
            Positioned(
              top: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.green,
                  size: 24,
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  language['icon'] as String,
                  style: const TextStyle(fontSize: 80),
                ),
                const SizedBox(height: 24),
                Text(
                  language['name'] as String,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  language['description'] as String,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 32),
      ),
    );
  }
}
