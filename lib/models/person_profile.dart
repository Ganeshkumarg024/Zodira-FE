class UserPersonProfile {
  final String? id;
  final String userId;
  final String name;
  final String birthDate;
  final String birthTime;
  final String birthPlace;
  final String gender;
  final String? createdAt;
  final String? zodiacSign;
  final String? moonSign;
  final String? nakshatra;

  UserPersonProfile({
    this.id,
    required this.userId,
    required this.name,
    required this.birthDate,
    required this.birthTime,
    required this.birthPlace,
    required this.gender,
    this.createdAt,
    this.zodiacSign,
    this.moonSign,
    this.nakshatra,
  });

  /// Construct from API response
  factory UserPersonProfile.fromJson(Map<String, dynamic> json) {
    return UserPersonProfile(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      birthDate: json['birth_date'],
      birthTime: json['birth_time'],
      birthPlace: json['birth_place'],
      gender: json['gender'],
      createdAt: json['createdAt'],
      zodiacSign: json['zodiac_sign'],
      moonSign: json['moon_sign'],
      nakshatra: json['nakshatra'],
    );
  }

  /// Convert to API request format
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'birth_date': birthDate,
      'birth_time': birthTime,
      'birth_place': birthPlace,
      'gender': gender,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }
}
