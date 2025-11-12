import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'auth_view.dart';
import 'create_profile_view.dart';
import 'dashboard_view.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        switch (auth.authState) {
          case AuthState.authenticated:
            // Enhanced logic to handle cached profiles and prevent unnecessary redirections
            if (auth.userProfile == null) {
              // If no profile in memory, try to load from cache or show loading
              return FutureBuilder<bool>(
                future: _checkCachedProfile(context, auth),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Scaffold(
                      body: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  } else if (snapshot.data == true) {
                    // Cached profile found, proceed to dashboard
                    return const DashboardView();
                  } else {
                    // No cached profile, redirect to create profile
                    return const CreateProfileView();
                  }
                },
              );
            } else if (!auth.userProfile!.profileComplete) {
              // Profile exists but incomplete - allow Google auth users to proceed
              if (auth.authType == 'google') {
                return const DashboardView();
              }
              return const CreateProfileView();
            } else {
              // Profile complete, proceed to main app
              return const DashboardView();
            }
          case AuthState.otpSent:
            return const AuthView();
          case AuthState.unauthenticated:
          case AuthState.error:
          default:
            return const AuthView();
        }
      },
    );
  }

  // Check if there's a cached profile available
  Future<bool> _checkCachedProfile(
      BuildContext context, AuthProvider auth) async {
    try {
      // Try to load cached profile if not in memory
      if (auth.userProfile == null) {
        // Force refresh of auth status to load cached profile
        await auth.checkAuthStatus();
        return auth.userProfile != null;
      }
      return true;
    } catch (e) {
      print('Error checking cached profile: $e');
      return false;
    }
  }
}
