import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/active_profile_provider.dart';
import '../models/user_profile.dart';
import '../models/person_profile.dart';
import '../services/profile_service.dart';
import '../services/auth_service.dart';
import '../services/cache_service.dart';
// Import theme
import '../theme/app_theme.dart';
import '../utils/navigation_utils.dart';

class ProfileManagementView extends StatefulWidget {
  const ProfileManagementView({super.key});

  @override
  State<ProfileManagementView> createState() => _ProfileManagementViewState();
}

class _ProfileManagementViewState extends State<ProfileManagementView>
    with TickerProviderStateMixin {
  late AnimationController _headerAnimationController;
  late AnimationController _profileAnimationController;
  late Animation<double> _headerAnimation;
  late Animation<double> _profileAnimation;

  // Real data state with enhanced caching
  List<dynamic> _profiles = [];
  dynamic _activeProfile;
  bool _isLoading = true;
  String? _error;
  bool _isBackgroundRefreshing = false;

  @override
  void initState() {
    super.initState();

    _headerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _profileAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _headerAnimation = CurvedAnimation(
      parent: _headerAnimationController,
      curve: Curves.easeInOut,
    );

    _profileAnimation = CurvedAnimation(
      parent: _profileAnimationController,
      curve: Curves.easeOutBack,
    );

    // Start animations
    Future.delayed(const Duration(milliseconds: 100), () {
      _headerAnimationController.forward();
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      _profileAnimationController.forward();
    });

    // Load real profile data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRealProfiles();
      _startAutoRefresh(); // Start automatic background refresh
    });
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    _profileAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadRealProfiles() async {
    setState(() => _isLoading = true);

    try {
      print('ProfileManagementView: Loading real profiles data...');

      // Try to load cached profiles data first (similar to dashboard pattern)
      final cachedProfiles = CacheService.get('profiles_data');
      if (cachedProfiles != null &&
          cachedProfiles is List &&
          cachedProfiles.isNotEmpty) {
        print('ProfileManagementView: Using cached profiles data');
        setState(() {
          _profiles = cachedProfiles;
          _activeProfile =
              cachedProfiles.isNotEmpty ? cachedProfiles.first : null;
          _isLoading = false; // show UI immediately from cache
        });
        // Load fresh data in background
        _loadProfilesInBackground();
      } else {
        // No cached data available, load fresh from backend
        await _loadProfilesFromBackend();
      }
    } catch (e) {
      print('ProfileManagementView: Error loading profiles: $e');

      // Final fallback: try to load from SharedPreferences if everything else fails
      try {
        final fallbackProfiles = await _loadProfilesFromPreferences();
        if (fallbackProfiles != null) {
          print('ProfileManagementView: Using SharedPreferences fallback');
          // Validate fallback data before using it
          if (_isValidProfilesData(fallbackProfiles)) {
            setState(() {
              _profiles = fallbackProfiles;
              _activeProfile =
                  fallbackProfiles.isNotEmpty ? fallbackProfiles.first : null;
              _isLoading = false; // show UI immediately from prefs
            });
          } else {
            print('ProfileManagementView: Fallback profiles data is invalid');
            setState(() {
              _error = e.toString();
              _isLoading = false;
            });
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Backend unavailable - Using cached data'),
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          setState(() => _error = e.toString());
        }
      } catch (fallbackError) {
        print(
            'ProfileManagementView: All fallback methods failed: $fallbackError');
        setState(() => _error =
            'Unable to load profiles data. Please check your connection.');
      }
    } finally {
      // Always end loading state after attempt (UI may already show cached data)
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadProfilesFromBackend() async {
    try {
      // Load fresh profiles from backend
      final profiles = await ProfileService.getProfiles();
      print(
          'ProfileManagementView: Loaded ${profiles.length} profiles from backend');

      // Validate profiles data before using it (similar to dashboard)
      if (_isValidProfilesData(profiles)) {
        // Cache the profiles data for redundancy (similar to dashboard)
        await CacheService.set('profiles_data', profiles,
            expiry: const Duration(hours: 2));

        // Also save to SharedPreferences as backup
        await _saveProfilesToPreferences(profiles);

        // For demo, assume first profile is active
        setState(() {
          _profiles = profiles;
          _activeProfile = profiles.isNotEmpty ? profiles.first : null;
          _isLoading = false;
        });
      } else {
        print('ProfileManagementView: Invalid profiles data received');
        throw Exception('Invalid profiles data structure');
      }
    } catch (e) {
      print('ProfileManagementView: Error loading from backend: $e');

      // Try to load from SharedPreferences backup if backend fails
      final cachedProfiles = await _loadProfilesFromPreferences();
      if (cachedProfiles != null) {
        print('ProfileManagementView: Using SharedPreferences backup data');
        setState(() {
          _profiles = cachedProfiles;
          _activeProfile =
              cachedProfiles.isNotEmpty ? cachedProfiles.first : null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Using cached data - Backend temporarily unavailable'),
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        throw e; // Re-throw if no cached data available
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadProfilesInBackground() async {
    try {
      // Load fresh data in background without blocking UI
      final profiles = await ProfileService.getProfiles();

      print(
          'ProfileManagementView: Background refresh loaded ${profiles.length} profiles');

      // Validate the fresh data before using it (similar to dashboard)
      if (_isValidProfilesData(profiles)) {
        // Update cache and state with fresh data
        await CacheService.set('profiles_data', profiles,
            expiry: const Duration(hours: 2));

        // Also save to SharedPreferences as backup
        await _saveProfilesToPreferences(profiles);

        setState(() {
          _profiles = profiles;
          _activeProfile = profiles.isNotEmpty ? profiles.first : null;
        });
      } else {
        print(
            'ProfileManagementView: Invalid profiles data received in background refresh');
        throw Exception('Invalid profiles data structure');
      }
    } catch (e) {
      print('ProfileManagementView: Background refresh failed: $e');

      // Try to load from SharedPreferences if background refresh fails
      try {
        final cachedProfiles = await _loadProfilesFromPreferences();
        if (cachedProfiles != null && _profiles.isEmpty) {
          print(
              'ProfileManagementView: Using SharedPreferences backup for background refresh');
          // Validate cached data before using it
          if (_isValidProfilesData(cachedProfiles)) {
            // Validate cached data before using it
            if (_isValidProfilesData(cachedProfiles)) {
              // Validate cached data before using it
              if (_isValidProfilesData(cachedProfiles)) {
                setState(() {
                  _profiles = cachedProfiles;
                  _activeProfile =
                      cachedProfiles.isNotEmpty ? cachedProfiles.first : null;
                });
              } else {
                print(
                    'ProfileManagementView: Background refresh fallback profiles data is invalid');
              }
            } else {
              print(
                  'ProfileManagementView: Backend fallback profiles data is invalid');
              throw e; // Re-throw if cached data is also invalid
            }
          } else {
            print(
                'ProfileManagementView: Cached profiles data is invalid, clearing cache');
            CacheService.remove('profiles_data');
            throw Exception('Invalid cached profiles data');
          }
        }
      } catch (cacheError) {
        print(
            'ProfileManagementView: SharedPreferences backup also failed: $cacheError');
      }
    }
  }

  // Save profiles data to SharedPreferences as backup
  Future<void> _saveProfilesToPreferences(List<dynamic> profiles) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Ensure JSON-serializable payload (map list)
      final serializable = profiles.map((p) {
        if (p is Map<String, dynamic>) return p;
        try {
          return (p as dynamic).toJson() as Map<String, dynamic>;
        } catch (_) {
          return <String, dynamic>{};
        }
      }).toList();
      final profilesJson = json.encode(serializable);
      await prefs.setString('cached_profiles_data', profilesJson);
      await prefs.setString(
          'cached_profiles_timestamp', DateTime.now().toIso8601String());
      print('ProfileManagementView: Profiles data saved to SharedPreferences');
    } catch (e) {
      print('ProfileManagementView: Error saving profiles to preferences: $e');
    }
  }

  // Load profiles data from SharedPreferences backup
  Future<List<dynamic>?> _loadProfilesFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final profilesJson = prefs.getString('cached_profiles_data');
      final timestampString = prefs.getString('cached_profiles_timestamp');

      if (profilesJson != null && timestampString != null) {
        final timestamp = DateTime.parse(timestampString);
        // Use cached data if it's less than 24 hours old
        if (DateTime.now().difference(timestamp).inHours < 24) {
          final decoded = json.decode(profilesJson);
          // Reconstruct typed profiles where possible
          List<dynamic> profiles;
          if (decoded is List) {
            profiles = decoded
                .whereType<Map<String, dynamic>>()
                .map((m) => ProfileResponse.fromJson(m))
                .toList();
          } else {
            profiles = [];
          }

          // Validate the cached data before returning it
          if (_isValidProfilesData(profiles)) {
            print(
                'ProfileManagementView: Loaded profiles from SharedPreferences backup');
            return profiles;
          } else {
            print(
                'ProfileManagementView: Cached profiles data is invalid, removing');
            await prefs.remove('cached_profiles_data');
            await prefs.remove('cached_profiles_timestamp');
          }
        } else {
          // Cached data is too old, remove it
          await prefs.remove('cached_profiles_data');
          await prefs.remove('cached_profiles_timestamp');
          print('ProfileManagementView: Cached profiles data expired, removed');
        }
      }
    } catch (e) {
      print(
          'ProfileManagementView: Error loading profiles from preferences: $e');
      // If there's any error, clear the corrupted cache
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('cached_profiles_data');
        await prefs.remove('cached_profiles_timestamp');
      } catch (clearError) {
        print(
            'ProfileManagementView: Error clearing corrupted cache: $clearError');
      }
    }
    return null;
  }

  void _switchActiveProfile(dynamic profile) {
    setState(() {
      _activeProfile = profile;
    });

    // Broadcast active profile change across app and persist snapshot
    try {
      final snap = <String, dynamic>{
        'id': profile.id?.toString() ?? '',
        'name': profile.name,
        'profilePicUrl': null,
        'zodiacSign': profile.zodiacSign,
        'moonSign': profile.moonSign,
        'nakshatra': profile.nakshatra,
        'birthPlace': profile.birthPlace,
      };
      Provider.of<ActiveProfileProvider>(context, listen: false)
          .setActiveProfile(id: (profile.id ?? '').toString(), snapshot: snap);
    } catch (_) {}
  }

  // Real-time refresh method (similar to dashboard)
  Future<void> _performRealTimeRefresh() async {
    if (_isBackgroundRefreshing)
      return; // Prevent multiple simultaneous refreshes

    setState(() => _isBackgroundRefreshing = true);

    try {
      print('ProfileManagementView: Starting real-time refresh...');

      // Load fresh data in background
      await _loadProfilesInBackground();

      print('ProfileManagementView: Real-time refresh completed successfully');
    } catch (e) {
      print('ProfileManagementView: Real-time refresh failed: $e');
    } finally {
      setState(() => _isBackgroundRefreshing = false);
    }
  }

  // Auto-refresh timer (similar to dashboard)
  void _startAutoRefresh() {
    // Refresh every 10 minutes (longer than dashboard since profiles change less frequently)
    Future.delayed(const Duration(minutes: 10), () {
      if (mounted && !_isBackgroundRefreshing) {
        _performRealTimeRefresh();
        _startAutoRefresh(); // Schedule next refresh
      }
    });
  }

  // Validate profiles data structure (accept both typed and map)
  bool _isValidProfilesData(List<dynamic> profiles) {
    try {
      if (profiles.isEmpty) return false;

      for (final profile in profiles) {
        if (profile is Map<String, dynamic>) {
          if (!profile.containsKey('id') || !profile.containsKey('name')) {
            return false;
          }
        } else {
          // Accept typed model objects with id and name
          try {
            final id = (profile as dynamic).id;
            final name = (profile as dynamic).name;
            if (id == null || (name == null || name.toString().isEmpty)) {
              return false;
            }
          } catch (_) {
            return false;
          }
        }
      }
      return true;
    } catch (e) {
      print('ProfileManagementView: Error validating profiles data: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadRealProfiles,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 20),
                      _buildActiveProfilesSection(),
                      const SizedBox(height: 24),
                      _buildQuickSwitchSection(),
                      const SizedBox(height: 24),
                      _buildCurrentProfileSection(),
                      const SizedBox(height: 24),
                      _buildAstrologicalSummary(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
      floatingActionButton: _error == null
          ? FloatingActionButton(
              onPressed:
                  _isBackgroundRefreshing ? null : _performRealTimeRefresh,
              child: _isBackgroundRefreshing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.refresh),
              tooltip: _isBackgroundRefreshing
                  ? 'Refreshing Profiles...'
                  : 'Refresh Profile Data',
              backgroundColor: _isBackgroundRefreshing
                  ? Colors.grey
                  : const Color(0xFFFFA726),
            )
          : null,
    );
  }

  // Widget _buildHeader() {
  //   return AnimatedBuilder(
  //     animation: _headerAnimation,
  //     builder: (context, child) {
  //       return Transform.translate(
  //         offset: Offset(0, -50 * (1 - _headerAnimation.value)),
  //         child: Opacity(
  //           opacity: _headerAnimation.value,
  //           child: Container(
  //             decoration: const BoxDecoration(
  //               gradient: LinearGradient(
  //                 begin: Alignment.topLeft,
  //                 end: Alignment.bottomRight,
  //                 colors: [
  //                   Color(0xFFFCD34D),
  //                   Color(0xFFF59E0B),
  //                 ],
  //               ),
  //             ),
  //             padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
  //             child: SafeArea(
  //               child: Column(
  //                 children: [
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                     children: [
  //                       GestureDetector(
  //                         onTap: () => Navigator.of(context).pop(),
  //                         child: Container(
  //                           width: 48,
  //                           height: 48,
  //                           decoration: BoxDecoration(
  //                             color: Colors.white24,
  //                             borderRadius: BorderRadius.circular(24),
  //                           ),
  //                           child: const Icon(
  //                             Icons.arrow_back,
  //                             color: Colors.white,
  //                             size: 24,
  //                           ),
  //                         ),
  //                       ),
  //                       const Text(
  //                         'Profile Management',
  //                         style: TextStyle(
  //                           fontSize: 24,
  //                           fontWeight: FontWeight.bold,
  //                           color: Colors.white,
  //                         ),
  //                       ),
  //                       GestureDetector(
  //                         onTap: () {
  //                           Navigator.pushNamed(context, '/create_profile');
  //                         },
  //                         child: Container(
  //                           width: 48,
  //                           height: 48,
  //                           decoration: BoxDecoration(
  //                             color: Colors.white.withOpacity(0.2),
  //                             borderRadius: BorderRadius.circular(24),
  //                           ),
  //                           child: const Icon(
  //                             Icons.add,
  //                             color: Colors.white,
  //                             size: 24,
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 16),
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                     children: [
  //                       Column(
  //                         crossAxisAlignment: CrossAxisAlignment.start,
  //                         children: [
  //                           const Text(
  //                             'Active Profiles',
  //                             style: TextStyle(
  //                               fontSize: 16,
  //                               color: Colors.white,
  //                               fontWeight: FontWeight.w500,
  //                             ),
  //                           ),
  //                           Consumer<ProfileProvider>(
  //                             builder: (context, profileProvider, child) =>
  //                                 Text(
  //                               '${profileProvider.personProfiles.length} of 5',
  //                               style: const TextStyle(
  //                                 fontSize: 24,
  //                                 fontWeight: FontWeight.bold,
  //                                 color: Colors.white,
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                       Column(
  //                         crossAxisAlignment: CrossAxisAlignment.end,
  //                         children: const [
  //                           Text(
  //                             'Premium Plan',
  //                             style: TextStyle(
  //                               fontSize: 16,
  //                               color: Colors.white,
  //                               fontWeight: FontWeight.w500,
  //                             ),
  //                           ),
  //                           Text(
  //                             'Upgrade for more',
  //                             style: TextStyle(
  //                               fontSize: 14,
  //                               color: Colors.white,
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => NavigationUtils.goBackOrDashboard(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profile Management',
                      style: AppTheme.titleLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Manage your account',
                      style: AppTheme.bodyMedium.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveProfilesSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: const Text(
        'Quick Switch',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2D3748),
        ),
      ),
    );
  }

  Widget _buildQuickSwitchSection() {
    return AnimatedBuilder(
      animation: _profileAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _profileAnimation.value,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ..._profiles.map((profile) {
                  final isActive =
                      _activeProfile != null && _activeProfile.id == profile.id;
                  return GestureDetector(
                    onTap: () => _switchActiveProfile(profile),
                    child: _buildQuickSwitchProfile(
                      '',
                      profile.name,
                      isActive ? 'Active' : 'Inactive',
                      isActive: isActive,
                    ),
                  );
                }).toList(),
                _buildQuickSwitchProfile(
                  '',
                  'Add New',
                  '',
                  isAddNew: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickSwitchProfile(String imageUrl, String name, String status,
      {bool isAddNew = false, bool isActive = false}) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            gradient: isActive
                ? const LinearGradient(
                    colors: [Color(0xFFFCD34D), Color(0xFFF59E0B)],
                  )
                : null,
            color: isAddNew ? Colors.grey.shade200 : null,
            borderRadius: BorderRadius.circular(35),
            border: isActive
                ? Border.all(color: const Color(0xFFFCD34D), width: 3)
                : null,
          ),
          child: isAddNew
              ? const Icon(Icons.add, color: Colors.grey, size: 32)
              : Container(
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Image.network(
                      imageUrl,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.person, color: Colors.grey),
                        );
                      },
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D3748),
          ),
        ),
        if (status.isNotEmpty)
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? const Color(0xFFFCD34D) : Colors.grey.shade600,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
      ],
    );
  }

  Widget _buildCurrentProfileSection() {
    if (_activeProfile == null) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        child: const Text('No active profile'),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Active Profile',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3748),
                ),
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit_outlined,
                    size: 16, color: Color(0xFFFCD34D)),
                label: const Text(
                  'Edit',
                  style: TextStyle(
                    color: Color(0xFFFCD34D),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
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
                Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFCD34D), Color(0xFFF59E0B)],
                        ),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(
                            color: const Color(0xFFFCD34D), width: 3),
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(37),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(37),
                          child: Image.network(
                            'https://images.unsplash.com/photo-1494790108755-2616b612b05b?w=150',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.orange.shade200,
                                child: const Icon(Icons.person,
                                    color: Colors.white, size: 40),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _activeProfile.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3748),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_activeProfile.birthDate} • ${_activeProfile.birthPlace}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF718096),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Active Profile',
                                style: TextStyle(
                                  color: Color(0xFF10B981),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _buildProfileDetail(
                        Icons.star,
                        'Zodiac Sign',
                        _activeProfile.zodiacSign ?? 'Calculating...',
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildProfileDetail(
                        Icons.nightlight_round,
                        'Moon Sign',
                        _activeProfile.moonSign ?? 'Calculating...',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAstrologicalSummary() {
    if (_activeProfile == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFEF3C7),
            Color(0xFFFCD34D),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFCD34D).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Real Astrology Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Zodiac: ${_activeProfile.zodiacSign ?? 'Calculating...'} | Moon: ${_activeProfile.moonSign ?? 'Calculating...'}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF4A5568),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Nakshatra: ${_activeProfile.nakshatra ?? 'Calculating...'} | Method: ${_activeProfile.astrologyCalculationMethod ?? 'Real API'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(
              _activeProfile.zodiacSign != null
                  ? Icons.star
                  : Icons.hourglass_empty,
              color: const Color(0xFFF59E0B),
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetail(IconData icon, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFFFCD34D), size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF718096),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
