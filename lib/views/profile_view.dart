import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/auth_provider.dart';
import '../models/user_profile.dart';
import '../widgets/custom_card.dart';
import '../theme/app_theme.dart';
import '../providers/active_profile_provider.dart';
import '../services/cache_service.dart';
import '../utils/navigation_utils.dart';
import '../services/storage_service.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userProfile = authProvider.userProfile;
    // Prefer shared active profile snapshot; fallback to cached snapshot
    final activeSnap = Provider.of<ActiveProfileProvider>(context)
            .activeProfileSnapshot ??
        (CacheService.get('active_profile_snapshot') as Map<String, dynamic>?);
    // If neither is available, we'll hydrate from persistent storage asynchronously

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            // Active Profile Overview from shared state/cache -> else account overview -> else cached user -> else light loader
            if (activeSnap != null)
              // Active profile (person) snapshot card (no backend hits)
              Container(
                padding: const EdgeInsets.all(24),
                child: CustomCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(40),
                          child: Image.network(
                            (activeSnap['profilePicUrl'] ?? '') as String,
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.orange.shade200,
                              child:
                                  const Icon(Icons.person, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        (activeSnap['name'] ?? 'Active Profile') as String,
                        style: AppTheme.headlineSmall
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          if ((activeSnap['zodiacSign'] ?? '')
                              .toString()
                              .isNotEmpty)
                            (activeSnap['zodiacSign'] as String),
                          if ((activeSnap['moonSign'] ?? '')
                              .toString()
                              .isNotEmpty)
                            (activeSnap['moonSign'] as String),
                          if ((activeSnap['nakshatra'] ?? '')
                              .toString()
                              .isNotEmpty)
                            (activeSnap['nakshatra'] as String),
                        ].where((e) => e.isNotEmpty).join(' • '),
                        style: AppTheme.bodyMedium
                            .copyWith(color: AppTheme.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else if (userProfile != null)
              _buildProfileInfo(context, userProfile)
            else
              FutureBuilder<Map<String, dynamic>?>(
                future: StorageService.getUserProfileData(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }
                  final cachedUser = snapshot.data;
                  if (cachedUser != null) {
                    return Container(
                      padding: const EdgeInsets.all(24),
                      child: CustomCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(40),
                              ),
                              child: const Icon(Icons.person,
                                  color: Colors.white, size: 36),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              (cachedUser['display_name'] ??
                                      cachedUser['displayName'] ??
                                      cachedUser['name'] ??
                                      'User')
                                  .toString(),
                              style: AppTheme.headlineSmall
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (cachedUser['email'] ??
                                      cachedUser['identifier'] ??
                                      '')
                                  .toString(),
                              style: AppTheme.bodyMedium
                                  .copyWith(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Text('No profile data found'),
                    ),
                  );
                },
              ),
            _buildSettings(context),
            _buildProfileManagement(context),
            _buildSupport(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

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
                      'My Profile',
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
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, '/create_profile');
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  FontAwesomeIcons.edit,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfo(BuildContext context, UserProfile userProfile) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: CustomCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(40),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: Image.network(
                  'https://storage.googleapis.com/uxpilot-auth.appspot.com/avatars/avatar-1.jpg',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              userProfile.displayName,
              style: AppTheme.headlineSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              userProfile.email ?? '',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildProfileStat('28', 'Age'),
                _buildProfileStat('Leo', 'Sign'),
                _buildProfileStat('5.0', 'Rating'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettings(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: AppTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _buildSettingItem(
            icon: FontAwesomeIcons.user,
            title: 'Personal Information',
            subtitle: 'Update your profile details',
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildSettingItem(
            icon: FontAwesomeIcons.calendarAlt,
            title: 'Birth Details',
            subtitle: 'Edit birth information',
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildSettingItem(
            icon: FontAwesomeIcons.bell,
            title: 'Notifications',
            subtitle: 'Manage notification preferences',
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildSettingItem(
            icon: FontAwesomeIcons.shieldAlt,
            title: 'Privacy & Security',
            subtitle: 'Control your privacy settings',
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildSettingItem(
            icon: FontAwesomeIcons.language,
            title: 'Language',
            subtitle: 'Choose your preferred language',
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildSettingItem(
            icon: FontAwesomeIcons.wallet,
            title: 'My Wallet',
            subtitle: 'Manage payments and transactions',
            onTap: () {
              Navigator.pushNamed(context, '/wallet');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileManagement(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile Management',
            style: AppTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _buildSettingItem(
            icon: FontAwesomeIcons.exchangeAlt,
            title: 'Switch Profile',
            subtitle: 'Change to a different profile',
            onTap: () {
              Navigator.pushNamed(context, '/profile-management');
            },
          ),
          const SizedBox(height: 12),
          _buildSettingItem(
            icon: FontAwesomeIcons.plus,
            title: 'Create New Profile',
            subtitle: 'Add another profile for family members',
            onTap: () {
              Navigator.pushNamed(context, '/create_profile');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSupport(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Support & Help',
            style: AppTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _buildSettingItem(
            icon: FontAwesomeIcons.questionCircle,
            title: 'Help Center',
            subtitle: 'Find answers to common questions',
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildSettingItem(
            icon: FontAwesomeIcons.headset,
            title: 'Contact Support',
            subtitle: 'Get help from our support team',
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildSettingItem(
            icon: FontAwesomeIcons.star,
            title: 'Rate App',
            subtitle: 'Share your feedback',
            onTap: () {},
          ),
          const SizedBox(height: 12),
          _buildSettingItem(
            icon: FontAwesomeIcons.signOutAlt,
            title: 'Logout',
            subtitle: 'Sign out of your account',
            onTap: () {
              Provider.of<AuthProvider>(context, listen: false).signOut();
            },
            textColor: AppTheme.errorColor,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStat(String value, String label) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Text(
            value,
            style: AppTheme.titleLarge.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: textColor ?? AppTheme.primaryColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.titleSmall.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.textSecondary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
