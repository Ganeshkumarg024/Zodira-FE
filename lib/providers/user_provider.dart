import 'package:flutter/material.dart';
import '../models/user_profile.dart';

class UserProvider with ChangeNotifier {
  UserProfile? _userProfile;

  // Getter
  UserProfile? get userProfile => _userProfile;

  // Setter
  void setUserProfile(UserProfile? userProfile) {
    _userProfile = userProfile;
    notifyListeners();
  }

  // Clear user profile on logout
  void clearUserProfile() {
    _userProfile = null;
    notifyListeners();
  }
}
