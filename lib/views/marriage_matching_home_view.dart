import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../models/marriage_matching_models.dart';
import '../services/astrology_service.dart';
import '../services/firebase_marriage_service.dart';
import '../theme/app_theme.dart';
import '../providers/marriage_matching_provider.dart';
import '../utils/navigation_utils.dart';
import '../models/enhanced_profile.dart';
import '../services/profile_service.dart';
import '../services/storage_service.dart';
import '../services/localization_service.dart';
import '../services/location_service.dart';

class MarriageMatchingHomeView extends StatefulWidget {
  const MarriageMatchingHomeView({super.key});

  @override
  State<MarriageMatchingHomeView> createState() =>
      _MarriageMatchingHomeViewState();
}

class _MarriageMatchingHomeViewState extends State<MarriageMatchingHomeView>
    with TickerProviderStateMixin {
  late ScrollController _scrollController;
  late TabController _tabController;
  bool _submitting = false;

  // Form controllers
  // Bride
  final TextEditingController _brideNameController = TextEditingController();
  final TextEditingController _brideDobController = TextEditingController();
  final TextEditingController _brideTimeController = TextEditingController();
  final TextEditingController _bridePlaceController = TextEditingController();
  final TextEditingController _brideLatController = TextEditingController();
  final TextEditingController _brideLonController = TextEditingController();
  final TextEditingController _brideTzController = TextEditingController();

  // Groom
  final TextEditingController _groomNameController = TextEditingController();
  final TextEditingController _groomDobController = TextEditingController();
  final TextEditingController _groomTimeController = TextEditingController();
  final TextEditingController _groomPlaceController = TextEditingController();
  final TextEditingController _groomLatController = TextEditingController();
  final TextEditingController _groomLonController = TextEditingController();
  final TextEditingController _groomTzController = TextEditingController();

  // Active user profile (read-only in UI)
  EnhancedProfile? _userProfile;
  bool _loadingProfile = true;
  String? _profileError;

  // Enhanced loading states
  String _loadingMessage = 'Checking Compatibility...';

  // Localization
  String _currentLanguage = 'en';

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _tabController = TabController(length: 2, vsync: this);
    _loadUserProfile();
    _loadCurrentLanguage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    _brideNameController.dispose();
    _brideDobController.dispose();
    _brideTimeController.dispose();
    _bridePlaceController.dispose();
    _brideLatController.dispose();
    _brideLonController.dispose();
    _brideTzController.dispose();
    _groomNameController.dispose();
    _groomDobController.dispose();
    _groomTimeController.dispose();
    _groomPlaceController.dispose();
    _groomLatController.dispose();
    _groomLonController.dispose();
    _groomTzController.dispose();
    _isGroomSelf = false;
    _isBrideSelf = false;
    super.dispose();
  }

  bool _isGroomSelf = false;
  bool _isBrideSelf = false;
  bool _loadingSelfProfile = false;

  Future<Map<String, dynamic>?> _fetchPersonProfile(String profileId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('person_profiles')
          .doc(profileId)
          .get();

      if (doc.exists) {
        return doc.data();
      } else {
        return null;
      }
    } catch (e) {
      print('Error fetching person profile: $e');
      return null;
    }
  }

  void _mapSelfProfileToControllers(Map<String, dynamic> profileData, String gender) {
    // Extract and format the data
    final name = profileData['name'] as String? ?? '';
    final birthDate = profileData['birth_date'] as String? ?? '';
    final birthTime = profileData['birth_time'] as String? ?? '';
    final birthPlace = profileData['birth_place'] as String? ?? '';

    // Format date from "1998-03-04" to "04/03/1998"
    String formattedDate = '';
    if (birthDate.isNotEmpty) {
      try {
        final parts = birthDate.split('-');
        if (parts.length == 3) {
          formattedDate = '${parts[2]}/${parts[1]}/${parts[0]}';
        }
      } catch (_) {
        formattedDate = birthDate;
      }
    }

    // Format time from "12:18:00" to "12:18"
    String formattedTime = '';
    if (birthTime.isNotEmpty) {
      try {
        final parts = birthTime.split(':');
        if (parts.length >= 2) {
          formattedTime = '${parts[0]}:${parts[1]}';
        }
      } catch (_) {
        formattedTime = birthTime;
      }
    }

    // Get coordinates from planetary_positions if available
    String latitude = '';
    String longitude = '';
    String timezone = '';

    final planetaryPositions = profileData['planetary_positions'] as Map<String, dynamic>?;
    if (planetaryPositions != null) {
      latitude = (planetaryPositions['latitude']?.toString() ?? '');
      longitude = (planetaryPositions['longitude']?.toString() ?? '');
      timezone = (planetaryPositions['timezone']?.toString() ?? '');
    }

    // Update the appropriate controllers based on gender
    if (gender == 'groom') {
      setState(() {
        _groomNameController.text = name;
        _groomDobController.text = formattedDate;
        _groomTimeController.text = formattedTime;
        _groomPlaceController.text = birthPlace;
        _groomLatController.text = latitude;
        _groomLonController.text = longitude;
        _groomTzController.text = timezone;
        _isGroomSelf = true;
        _isBrideSelf = false; // Hide bride self button
      });
    } else if (gender == 'bride') {
      setState(() {
        _brideNameController.text = name;
        _brideDobController.text = formattedDate;
        _brideTimeController.text = formattedTime;
        _bridePlaceController.text = birthPlace;
        _brideLatController.text = latitude;
        _brideLonController.text = longitude;
        _brideTzController.text = timezone;
        _isBrideSelf = true;
        _isGroomSelf = false; // Hide groom self button
      });
    }
  }

  Future<void> _onSelfButtonClicked(String gender) async {
    if (_userProfile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No user profile found')),
      );
      return;
    }

    setState(() {
      _loadingSelfProfile = true;
    });

    try {
      final profileData = await _fetchPersonProfile(_userProfile!.id);

      if (profileData != null) {
        _mapSelfProfileToControllers(profileData, gender);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$gender profile loaded successfully'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No profile data found for $gender'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading $gender profile: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    } finally {
      setState(() {
        _loadingSelfProfile = false;
      });
    }
  }

  void _clearGroomFields() {
    _groomNameController.clear();
    _groomDobController.clear();
    _groomTimeController.clear();
    _groomPlaceController.clear();
    _groomLatController.clear();
    _groomLonController.clear();
    _groomTzController.clear();
  }

  void _clearBrideFields() {
    _brideNameController.clear();
    _brideDobController.clear();
    _brideTimeController.clear();
    _bridePlaceController.clear();
    _brideLatController.clear();
    _brideLonController.clear();
    _brideTzController.clear();
  }

  void _scrollToNewCompatibilityCheck() {
    _scrollController.animateTo(
      600.0, // Approximate position of New Compatibility Check section
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text = '${picked.day}/${picked.month}/${picked.year}';
    }
  }

  Future<void> _selectTime(BuildContext context, TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _loadUserProfile() async {
    setState(() {
      _loadingProfile = true;
      _profileError = null;
    });
    try {
      final profiles = await ProfileService.getProfiles();
      if (profiles.isNotEmpty) {
        setState(() {
          final ep = EnhancedProfile.fromJson(profiles.first.toJson());
          _userProfile = ep;
          _loadingProfile = false;
        });
        try {
          await StorageService.saveUserProfileData(profiles.first.toJson());
        } catch (_) {}
      } else {
        setState(() {
          _profileError = 'No profile found. Create a profile to continue.';
          _loadingProfile = false;
        });
      }
    } catch (e) {
      try {
        final cached = await StorageService.getUserProfileData();
        if (cached != null) {
          setState(() {
            _userProfile = EnhancedProfile.fromJson(cached);
            _loadingProfile = false;
          });
          return;
        }
      } catch (_) {}
      setState(() {
        _profileError = 'Failed to load your profile';
        _loadingProfile = false;
      });
    }
  }

  Future<void> _loadCurrentLanguage() async {
    final language = await LocalizationService.getCurrentLanguage();
    setState(() {
      _currentLanguage = language;
    });
  }

  Future<void> _changeLanguage(String languageCode) async {
    await LocalizationService.setLanguage(languageCode);
    setState(() {
      _currentLanguage = languageCode;
    });
    // Show confirmation message
    final languageName =
        LocalizationService.supportedLanguages[languageCode] ?? 'English';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Language changed to $languageName')),
    );
  }

  Future<void> _detectLocation(TextEditingController latController, TextEditingController lonController, TextEditingController tzController) async {
    final snack = ScaffoldMessenger.of(context);

    try {
      setState(() => _loadingMessage = 'Detecting location...');

      final locationData = await LocationService.getLocationAndTimezone();

      if (locationData != null) {
        latController.text = locationData['latitude'].toString();
        lonController.text = locationData['longitude'].toString();
        tzController.text = locationData['timezone'].toString();

        snack.showSnackBar(const SnackBar(
          content: Text('Location detected successfully'),
          backgroundColor: AppTheme.successColor,
        ));
      } else {
        // Check if location services are available
        final serviceEnabled = await LocationService.isLocationServiceEnabled();
        final permission = await LocationService.checkPermission();

        if (!serviceEnabled) {
          snack.showSnackBar(const SnackBar(
            content: Text(
                'Location services are disabled. Please enable them in device settings.'),
          ));
        } else if (permission == LocationPermission.denied) {
          snack.showSnackBar(const SnackBar(
            content: Text(
                'Location permission denied. Please grant permission to use this feature.'),
          ));
        } else {
          snack.showSnackBar(const SnackBar(
            content: Text(
                'Unable to detect location. Please enter coordinates manually.'),
          ));
        }
      }
    } catch (e) {
      snack.showSnackBar(SnackBar(
        content: Text('Error detecting location: $e'),
        backgroundColor: AppTheme.errorColor,
      ));
    } finally {
      setState(() => _loadingMessage = 'Checking Compatibility...');
    }
  }

  Widget _buildUserProfileReadonly() {
    final p = _userProfile;
    if (p == null) {
      return const SizedBox.shrink();
    }
    String dateStr = '';
    if (p.birthDate != null) {
      final d = p.birthDate!;
      dateStr =
          '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    }
    String timeStr = '';
    if (p.birthTime != null) {
      final t = p.birthTime!;
      timeStr =
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildReadOnlyField('Full Name', p.name ?? ''),
          const SizedBox(height: 12),
          _buildReadOnlyField('Gender', (p.gender ?? '').toString()),
          const SizedBox(height: 12),
          _buildReadOnlyField('Date of Birth', dateStr),
          const SizedBox(height: 12),
          _buildReadOnlyField('Time of Birth', timeStr),
          const SizedBox(height: 12),
          _buildReadOnlyField('Birth Place', p.birthPlace ?? ''),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return TextField(
      controller: TextEditingController(text: value),
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Future<void> _submitCompatibilityCheck() async {
    final snack = ScaffoldMessenger.of(context);

    // Enhanced validation with detailed error messages
    final groomValidation = _validatePersonData(
        _groomNameController.text.trim(),
        _groomDobController.text.trim(),
        _groomTimeController.text.trim(),
        _groomPlaceController.text.trim(),
        _groomLatController.text.trim(),
        _groomLonController.text.trim(),
        _groomTzController.text.trim(),
        'Groom');

    final brideValidation = _validatePersonData(
        _brideNameController.text.trim(),
        _brideDobController.text.trim(),
        _brideTimeController.text.trim(),
        _bridePlaceController.text.trim(),
        _brideLatController.text.trim(),
        _brideLonController.text.trim(),
        _brideTzController.text.trim(),
        'Bride');

    if (groomValidation != null) {
      snack.showSnackBar(SnackBar(
        content: Text(groomValidation),
        backgroundColor: AppTheme.errorColor,
      ));
      return;
    }

    if (brideValidation != null) {
      snack.showSnackBar(SnackBar(
        content: Text(brideValidation),
        backgroundColor: AppTheme.errorColor,
      ));
      return;
    }

    // Check if at least groom data is provided
    if (_groomNameController.text.trim().isEmpty &&
        _brideNameController.text.trim().isEmpty) {
      snack.showSnackBar(const SnackBar(
        content: Text(
            'Please provide at least Groom details for compatibility check'),
      ));
      return;
    }

    // Parse date and time
    DateTime? _parseDate(String input) {
      if (input.trim().isEmpty) return null;
      try {
        if (input.contains('/')) {
          final parts = input.split('/');
          if (parts.length == 3) {
            final d = int.parse(parts[0]);
            final m = int.parse(parts[1]);
            final y = int.parse(parts[2]);
            return DateTime(y, m, d);
          }
        }
        return null;
      } catch (_) {
        return null;
      }
    }

    TimeOfDay? _parseTime(String input) {
      if (input.trim().isEmpty) return null;
      try {
        final parts = input.split(':');
        if (parts.length >= 2) {
          final h = int.parse(parts[0]);
          final m = int.parse(parts[1]);
          if (h >= 0 && h <= 23 && m >= 0 && m <= 59) {
            return TimeOfDay(hour: h, minute: m);
          }
        }
        return null;
      } catch (_) {
        return null;
      }
    }

    double? _parseDouble(String input) {
      if (input.trim().isEmpty) return null;
      try {
        return double.parse(input.trim());
      } catch (_) {
        return null;
      }
    }

    final gDob = _parseDate(_groomDobController.text.trim());
    final gTob = _parseTime(_groomTimeController.text.trim());
    final bDob = _parseDate(_brideDobController.text.trim());
    final bTob = _parseTime(_brideTimeController.text.trim());

    // Check if we have minimum required data for at least one person
    final hasGroomData = _groomNameController.text.trim().isNotEmpty &&
        gDob != null &&
        gTob != null &&
        _groomPlaceController.text.trim().isNotEmpty;

    final hasBrideData = _brideNameController.text.trim().isNotEmpty &&
        bDob != null &&
        bTob != null &&
        _bridePlaceController.text.trim().isNotEmpty;

    if (!hasGroomData && !hasBrideData) {
      snack.showSnackBar(const SnackBar(
        content: Text('Please provide complete details for at least the Groom'),
      ));
      return;
    }

    setState(() {
      _submitting = true;
      _loadingMessage = 'Validating input data...';
    });

    // Create groom profile if data is available
    MarriagePersonProfile? groom;
    if (hasGroomData) {
      setState(() => _loadingMessage = 'Preparing Groom profile...');
      await Future.delayed(const Duration(milliseconds: 500));

      groom = MarriagePersonProfile(
        name: _groomNameController.text.trim(),
        gender: Gender.male,
        birthDate: gDob!,
        birthTime: gTob!,
        birthPlace: _groomPlaceController.text.trim(),
        zodiacSign: null,
        latitude: _parseDouble(_groomLatController.text.trim()),
        longitude: _parseDouble(_groomLonController.text.trim()),
        timezone: _groomTzController.text.trim().isNotEmpty ? _groomTzController.text.trim() : null,
      );
    }

    // Create bride profile if data is available
    MarriagePersonProfile? bride;
    if (hasBrideData) {
      setState(() => _loadingMessage = 'Preparing Bride profile...');
      await Future.delayed(const Duration(milliseconds: 500));

      bride = MarriagePersonProfile(
        name: _brideNameController.text.trim(),
        gender: Gender.female,
        birthDate: bDob!,
        birthTime: bTob!,
        birthPlace: _bridePlaceController.text.trim(),
        zodiacSign: null,
        latitude: _parseDouble(_brideLatController.text.trim()),
        longitude: _parseDouble(_brideLonController.text.trim()),
        timezone: _brideTzController.text.trim().isNotEmpty ? _brideTzController.text.trim() : null,
      );
    }

    // Ensure we have at least groom data
    if (groom == null) {
      setState(() => _submitting = false);
      snack.showSnackBar(const SnackBar(
        content: Text('Groom details are required for compatibility check'),
      ));
      return;
    }

    setState(() => _loadingMessage = 'Analyzing astrological compatibility...');

    final provider = context.read<MarriageMatchingProvider>();
    final match = await provider.generateMarriageMatch(
      male: groom,
      female: bride ?? groom, // Use groom as placeholder if bride is null
      matchingType: 'Basic Compatibility',
      reportLanguage: 'English',
    );

    setState(() => _submitting = false);

    if (match == null) {
      final errorMessage = provider.error ?? 'Failed to generate compatibility';
      print('Error: $errorMessage');

      snack.showSnackBar(SnackBar(
        content: Text('Failed: $errorMessage'),
        backgroundColor: AppTheme.errorColor,
        duration: const Duration(seconds: 5),
      ));
      return;
    }

    // Success - navigate to report page
    print('Success! Navigating to report page with match: ${match.id}');

    snack.showSnackBar(SnackBar(
      content: const Text('Compatibility check completed successfully!'),
      backgroundColor: AppTheme.successColor,
      duration: const Duration(seconds: 2),
    ));

    // Navigate after a brief delay to show success message
    await Future.delayed(const Duration(milliseconds: 1500));

    Navigator.pushNamed(
      context,
      '/marriage-report',
      arguments: match,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            _buildCosmicCompatibility(),
            const SizedBox(height: 32),
            _buildQuickActions(),
            const SizedBox(height: 32),
            _buildNewCompatibilityCheck(),
            const SizedBox(height: 32),
            _buildRecentMatches(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final iconSize = isVerySmallScreen ? 18.0 : 20.0;
    final containerSize = isVerySmallScreen ? 36.0 : 40.0;

    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight + 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          boxShadow: [AppTheme.mediumShadow],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back
              SizedBox(
                width: containerSize,
                height: containerSize,
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () => NavigationUtils.goBackOrDashboard(context),
                  icon: Icon(Icons.arrow_back_ios,
                      color: Colors.white, size: iconSize),
                ),
              ),
              // Title
              Text(
                'Marriage Matching',
                style: AppTheme.titleLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: isVerySmallScreen ? 18 : null,
                ),
              ),
              // Language selector and share
              Row(
                children: [
                  // Language selector
                  PopupMenuButton<String>(
                    onSelected: _changeLanguage,
                    child: Container(
                      width: containerSize,
                      height: containerSize,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(containerSize / 2),
                      ),
                      child: Icon(Icons.language,
                          color: Colors.white, size: iconSize),
                    ),
                    itemBuilder: (context) => LocalizationService
                        .supportedLanguages.entries
                        .map((entry) {
                      return PopupMenuItem<String>(
                        value: entry.key,
                        child: Text(
                          entry.value,
                          style: TextStyle(
                            color: _currentLanguage == entry.key
                                ? AppTheme.primaryColor
                                : null,
                            fontWeight: _currentLanguage == entry.key
                                ? FontWeight.bold
                                : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(width: 8),
                  // Share placeholder
                  Container(
                    width: containerSize,
                    height: containerSize,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(containerSize / 2),
                    ),
                    child: Icon(Icons.share, color: Colors.white, size: iconSize),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCosmicCompatibility() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite,
                color: AppTheme.primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Cosmic Compatibility',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Discover your marriage compatibility through ancient Vedic astrology',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            // const SizedBox(height: 24),
            // Row(
            //   children: [
            //     Expanded(
            //       child: _buildCompatibilityCard('36', 'Total Gunas', AppTheme.successColor),
            //     ),
            //     const SizedBox(width: 12),
            //     Expanded(
            //       child: _buildCompatibilityCard('18', 'Min Required', AppTheme.blueColor),
            //     ),
            //     const SizedBox(width: 12),
            //     Expanded(
            //       child: _buildCompatibilityCard('8', 'Aspects', AppTheme.purpleColor),
            //     ),
            //   ],
            // ),

            const SizedBox(height: 24),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildCompatibilityCard(
                        '36', 'Total Gunas', AppTheme.successColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCompatibilityCard(
                        '18', 'Min Required', AppTheme.blueColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCompatibilityCard(
                        '8', 'Aspects', AppTheme.purpleColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildCompatibilityCard(String value, String label, Color color) {
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: color.withOpacity(0.1),
  //       borderRadius: BorderRadius.circular(12),
  //     ),
  //     child: Column(
  //       children: [
  //         Text(
  //           value,
  //           style: TextStyle(
  //             fontSize: 18,
  //             fontWeight: FontWeight.bold,
  //             color: color,
  //           ),
  //         ),
  //         const SizedBox(height: 4),
  //         Text(
  //           label,
  //           style: TextStyle(
  //             fontSize: 12,
  //             color: color,
  //             fontWeight: FontWeight.w500,
  //           ),
  //           textAlign: TextAlign.center,
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildCompatibilityCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center, // Center the content vertically
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  'Start compatibility check',
                  Icons.add,
                  AppTheme.primaryGradient,
                  _scrollToNewCompatibilityCheck,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildActionButton(
                  'Find existing profiles',
                  Icons.search,
                  const LinearGradient(
                    colors: [Color(0xFFE5E7EB), Color(0xFFD1D5DB)],
                  ),
                  () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
      String text, IconData icon, Gradient gradient, VoidCallback onPressed) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: text == 'Find existing profiles'
                      ? Colors.grey.shade700
                      : Colors.white,
                  size: 24,
                ),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: TextStyle(
                    color: text == 'Find existing profiles'
                        ? Colors.grey.shade700
                        : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNewCompatibilityCheck() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'New Compatibility Check',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Enter Groom and Bride details and tap "Check Compatibility".',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.grey.shade600,
                  tabs: const [
                    Tab(text: 'Groom'),
                    Tab(text: 'Bride'),
                  ],
                ),
                SizedBox(
                  height: 300,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildProfileForm(
                        _groomNameController,
                        _groomDobController,
                        _groomTimeController,
                        _groomPlaceController,
                        _groomLatController,
                        _groomLonController,
                        _groomTzController,
                        'Groom',
                      ),
                      _buildProfileForm(
                        _brideNameController,
                        _brideDobController,
                        _brideTimeController,
                        _bridePlaceController,
                        _brideLatController,
                        _brideLonController,
                        _brideTzController,
                        'Bride',
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submitCompatibilityCheck,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _submitting
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _loadingMessage,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            )
                          : const Text(
                              'Check Compatibility',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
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

  Widget _buildProfileForm(
      TextEditingController nameController,
      TextEditingController dobController,
      TextEditingController timeController,
      TextEditingController placeController,
      TextEditingController latController,
      TextEditingController lonController,
      TextEditingController tzController,
      String label) {

    final isGroomTab = label == 'Groom';
    final isSelfActive = isGroomTab ? _isGroomSelf : _isBrideSelf;
    final shouldShowSelfButton = isGroomTab ? !_isBrideSelf : !_isGroomSelf;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Self Button Row
            if (shouldShowSelfButton)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                child: ElevatedButton.icon(
                  onPressed: _loadingSelfProfile
                      ? null
                      : () => _onSelfButtonClicked(isGroomTab ? 'groom' : 'bride'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    foregroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  icon: _loadingSelfProfile
                      ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.primaryColor),
                    ),
                  )
                      : Icon(Icons.person, size: 20),
                  label: _loadingSelfProfile
                      ? Text('Loading...')
                      : Text('Use My Profile as $label'),
                ),
              ),

            // Self Active Indicator
            if (isSelfActive)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.successColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.successColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Using your profile data',
                      style: TextStyle(
                        color: AppTheme.successColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(Icons.close, size: 18),
                      onPressed: () {
                        setState(() {
                          if (isGroomTab) {
                            _isGroomSelf = false;
                            _clearGroomFields();
                          } else {
                            _isBrideSelf = false;
                            _clearBrideFields();
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),

            _buildTextField(nameController, 'Full Name', Icons.person),
            const SizedBox(height: 16),
            _buildTextField(
              dobController,
              'Date of Birth (DD/MM/YYYY)',
              Icons.calendar_today,
              onSuffixTab: () => _selectDate(context, dobController),
            ),
            const SizedBox(height: 16),
            _buildTextField(
              timeController,
              'Time of Birth (HH:MM)',
              Icons.access_time,
              onSuffixTab: () => _selectTime(context, timeController),
            ),
            const SizedBox(height: 16),
            _buildTextField(placeController, 'Birth Place', Icons.location_on),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    TextEditingController(),
                    'Latitude (e.g., 19.0760)',
                    Icons.my_location,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    onPressed: () => _detectLocation(
                      latController,
                      lonController,
                      tzController,
                    ),
                    icon: Icon(Icons.gps_fixed,
                        color: AppTheme.primaryColor, size: 20),
                    tooltip: 'Detect Location',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTextField(
              TextEditingController(),
              'Longitude (e.g., 72.8777)',
              Icons.explore,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
            ),
            const SizedBox(height: 16),
            _buildTextField(
              tzController,
              'Time Zone (e.g., Asia/Kolkata or +05:30)',
              Icons.public,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String hint, IconData icon,
      {VoidCallback? onSuffixTab, TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      readOnly: onSuffixTab != null, // read-only for date/time pickers
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.primaryColor),
        suffixIcon: onSuffixTab != null
            ? IconButton(
                icon: Icon(icon, color: AppTheme.primaryColor),
                onPressed: onSuffixTab,
              )
            : null,
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
        ),
      ),
    );
  }

  Widget _buildRecentMatches() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Matches',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: AppTheme.secondaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildRecentMatchCard(),
          const SizedBox(height: 16),
          _buildRecentMatchCard(),
        ],
      ),
    );
  }

  Widget _buildRecentMatchCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Row(
                children: [
                  Icon(Icons.male, color: AppTheme.blueColor, size: 24),
                  Icon(Icons.female, color: AppTheme.pinkColor, size: 24),
                ],
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Priya Sharma & Arjun Patel',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    Text(
                      'Checked 2 days ago',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '28/36',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.successColor,
                    ),
                  ),
                  const Text(
                    'Excellent Match',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildAspectIndicator(
                  'Mental', Icons.check, AppTheme.successColor),
              _buildAspectIndicator('Physical', Icons.remove, Colors.orange),
              _buildAspectIndicator(
                  'Spiritual', Icons.close, AppTheme.errorColor),
              _buildAspectIndicator(
                  'Financial', Icons.check, AppTheme.successColor),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {

              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'View Detailed Report',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAspectIndicator(String label, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Enhanced validation method for person data
  String? _validatePersonData(String name, String dob, String time,
      String place, String lat, String lon, String tz, String personType) {
    if (name.isEmpty) {
      return '$personType name is required';
    }

    // Validate date format (DD/MM/YYYY or ISO 8601)
    if (dob.isEmpty) {
      return '$personType date of birth is required';
    }

    DateTime? parsedDate;
    if (dob.contains('/')) {
      // DD/MM/YYYY format
      final parts = dob.split('/');
      if (parts.length != 3) {
        return '$personType date format should be DD/MM/YYYY';
      }
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);

      if (day == null ||
          month == null ||
          year == null ||
          day < 1 ||
          day > 31 ||
          month < 1 ||
          month > 12 ||
          year < 1900 ||
          year > DateTime.now().year) {
        return 'Invalid $personType date of birth';
      }
      parsedDate = DateTime(year, month, day);
    } else {
      // Try ISO 8601 format
      parsedDate = DateTime.tryParse(dob);
      if (parsedDate == null) {
        return '$personType date format should be DD/MM/YYYY or YYYY-MM-DD';
      }
    }

    // Validate time format (HH:MM)
    if (time.isEmpty) {
      return '$personType time of birth is required';
    }

    final timeParts = time.split(':');
    if (timeParts.length < 2) {
      return '$personType time format should be HH:MM';
    }

    final hour = int.tryParse(timeParts[0]);
    final minute = int.tryParse(timeParts[1]);

    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return 'Invalid $personType time of birth';
    }

    if (place.isEmpty) {
      return '$personType birth place is required';
    }

    // Validate coordinates if provided
    // if (lat.isNotEmpty) {
    //   final latitude = double.tryParse(lat);
    //   if (latitude == null || latitude < -90 || latitude > 90) {
    //     return 'Invalid $personType latitude (should be -90 to 90)';
    //   }
    // }
    //
    // if (lon.isNotEmpty) {
    //   final longitude = double.tryParse(lon);
    //   if (longitude == null || longitude < -180 || longitude > 180) {
    //     return 'Invalid $personType longitude (should be -180 to 180)';
    //   }
    // }

    // Validate timezone if provided
    // if (tz.isNotEmpty &&
    //     !tz.contains('/') &&
    //     !tz.contains('+') &&
    //     !tz.contains('-')) {
    //   return 'Invalid $personType timezone format (use formats like Asia/Kolkata or +05:30)';
    // }

    return null; // No errors
  }
}
