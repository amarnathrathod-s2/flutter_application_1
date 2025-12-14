import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';
import '../widgets/avatar_creator.dart';
import '../widgets/avatar_display.dart';
import '../services/avatar_service.dart';

class EnhancedProfileSetupPage extends StatefulWidget {
  const EnhancedProfileSetupPage({Key? key}) : super(key: key);

  @override
  State<EnhancedProfileSetupPage> createState() => _EnhancedProfileSetupPageState();
}

class _EnhancedProfileSetupPageState extends State<EnhancedProfileSetupPage> with TickerProviderStateMixin {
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
  String? _avatarUrl; // 3D Avatar URL

  // Gender & Sexuality
  String? _selectedGender;
  String? _preferredPartnerGender;
  String? _sexuality;
  String? _location;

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
    _loadSavedAvatar();
  }

  void _loadSavedAvatar() async {
    final savedAvatar = await AvatarService.getSavedAvatarUrl();
    if (savedAvatar != null) {
      setState(() {
        _avatarUrl = savedAvatar;
      });
    }
  }

  void _createAvatar() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AvatarCreator(
          onAvatarCreated: (avatarUrl) {
            setState(() {
              _avatarUrl = avatarUrl;
            });
          },
        ),
      ),
    );
  }

  Widget _buildBasicInfoStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Basic Information',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          Center(
            child: Column(
              children: [
                AvatarDisplay(
                  avatarUrl: _avatarUrl,
                  size: 120,
                  onTap: _createAvatar,
                ),
                const SizedBox(height: 10),
                Text(
                  _avatarUrl == null ? 'Tap to create your 3D avatar' : 'Tap to edit avatar',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          TextFormField(
            controller: _firstNameController,
            decoration: const InputDecoration(
              labelText: 'First Name *',
              border: OutlineInputBorder(),
            ),
            validator: (value) => value?.isEmpty == true ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _lastNameController,
            decoration: const InputDecoration(
              labelText: 'Last Name *',
              border: OutlineInputBorder(),
            ),
            validator: (value) => value?.isEmpty == true ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _stageNameController,
            decoration: const InputDecoration(
              labelText: 'Stage Name (Optional)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gender & Preferences',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          DropdownButtonFormField<String>(
            value: _selectedGender,
            decoration: const InputDecoration(
              labelText: 'Gender *',
              border: OutlineInputBorder(),
            ),
            items: ['Male', 'Female', 'Non-binary', 'Other'].map((gender) {
              return DropdownMenuItem(value: gender, child: Text(gender));
            }).toList(),
            onChanged: (value) => setState(() => _selectedGender = value),
            validator: (value) => value == null ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _sexuality,
            decoration: const InputDecoration(
              labelText: 'Sexuality',
              border: OutlineInputBorder(),
            ),
            items: ['Straight', 'Gay', 'Lesbian', 'Bisexual', 'Pansexual', 'Other'].map((sexuality) {
              return DropdownMenuItem(value: sexuality, child: Text(sexuality));
            }).toList(),
            onChanged: (value) => setState(() => _sexuality = value),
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
    final profileData = {
      'firstName': _firstNameController.text,
      'lastName': _lastNameController.text,
      'stageName': _stageNameController.text,
      'gender': _selectedGender,
      'sexuality': _sexuality,
      'avatarUrl': _avatarUrl,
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
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_currentStep + 1) / _totalSteps,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.deepPurple),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentStep = index),
                children: [
                  _buildBasicInfoStep(),
                  _buildGenderStep(),
                  // Add more steps as needed
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentStep > 0)
                    ElevatedButton(
                      onPressed: _previousStep,
                      child: const Text('Previous'),
                    )
                  else
                    const SizedBox(),
                  ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_currentStep == _totalSteps - 1 ? 'Complete' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
}