import 'package:flutter/foundation.dart';

class UserProfile {
  final String id;
  final String? email;
  final String? phone;
  final String displayName;
  final String subscriptionType;
  final String language;
  final String timezone;
  final bool profileComplete;
  final String? zodiacSign;

  UserProfile({
    required this.id,
    this.email,
    this.phone,
    required this.displayName,
    required this.subscriptionType,
    required this.language,
    required this.timezone,
    this.zodiacSign,
    this.profileComplete = false,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? json['uid'] ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      displayName: json['display_name'] ?? json['displayName'] ?? 'User',
      subscriptionType: json['subscription_type'] ?? 'free',
      language: json['language'] ?? 'en',
      timezone: json['timezone'] ?? 'Asia/Kolkata',
      profileComplete:
          json['profile_complete'] ?? json['profileComplete'] ?? false,
      zodiacSign: json['zodiac_sign'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'display_name': displayName,
      'subscription_type': subscriptionType,
      'language': language,
      'timezone': timezone,
      'profile_complete': profileComplete,
      'zodiac_sign': zodiacSign,
    };
  }
}
