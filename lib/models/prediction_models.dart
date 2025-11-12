import 'package:flutter/material.dart';

/// Profile model for predictions
class PredictionProfile {
  final String name;
  final DateTime birthDate;
  final String birthPlace;
  final String nakshatra;
  final String? imageUrl;

  const PredictionProfile({
    required this.name,
    required this.birthDate,
    required this.birthPlace,
    required this.nakshatra,
    this.imageUrl,
  });

  factory PredictionProfile.fromJson(Map<String, dynamic> json) {
    return PredictionProfile(
      name: json['name'] ?? '',
      birthDate: DateTime.parse(json['birthDate'] ?? ''),
      birthPlace: json['birthPlace'] ?? '',
      nakshatra: json['nakshatra'] ?? '',
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'birthDate': birthDate.toIso8601String(),
      'birthPlace': birthPlace,
      'nakshatra': nakshatra,
      'imageUrl': imageUrl,
    };
  }
}

/// Prediction category types
enum PredictionType {
  daily,
  weekly,
  monthly,
}

/// Prediction category model
class PredictionCategory {
  final String title;
  final String subtitle;
  final String emoji;
  final IconData icon;
  final Color color;
  final String key;
  final String description;
  final Map<String, dynamic> additionalData;

  const PredictionCategory({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.icon,
    required this.color,
    required this.key,
    required this.description,
    this.additionalData = const {},
  });

  factory PredictionCategory.fromJson(Map<String, dynamic> json) {
    return PredictionCategory(
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      emoji: json['emoji'] ?? '',
      icon: IconData(json['iconCode'] ?? 0, fontFamily: 'MaterialIcons'),
      color: Color(json['color'] ?? 0xFFFCD34D),
      key: json['key'] ?? '',
      description: json['description'] ?? '',
      additionalData: json['additionalData'] ?? {},
    );
  }
}

/// Prediction result model
class PredictionResult {
  final PredictionType type;
  final DateTime date;
  final List<PredictionCategory> categories;
  final String overallSummary;

  const PredictionResult({
    required this.type,
    required this.date,
    required this.categories,
    required this.overallSummary,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      type: PredictionType.values[json['type'] ?? 0],
      date: DateTime.parse(json['date'] ?? ''),
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => PredictionCategory.fromJson(e))
              .toList() ??
          [],
      overallSummary: json['overallSummary'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.index,
      'date': date.toIso8601String(),
      'categories': categories.map((e) => e.toString()).toList(), // Simplified
      'overallSummary': overallSummary,
    };
  }
}

/// Weekly prediction day model
class WeeklyPredictionDay {
  final String day;
  final int date;
  final String mood;
  final bool isActive;
  final bool isBestDay;
  final bool isChallenging;

  const WeeklyPredictionDay({
    required this.day,
    required this.date,
    required this.mood,
    this.isActive = false,
    this.isBestDay = false,
    this.isChallenging = false,
  });
}

/// Daily prediction model
class DailyPrediction {
  final String title;
  final String subtitle;
  final String description;
  final String moodIcon;
  final int? energyLevel;
  final int? luckFactor;

  const DailyPrediction({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.moodIcon,
    this.energyLevel,
    this.luckFactor,
  });

  factory DailyPrediction.fromJson(Map<String, dynamic> json) {
    return DailyPrediction(
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      description: json['description'] ?? '',
      moodIcon: json['moodIcon'] ?? '',
      energyLevel: json['energyLevel'],
      luckFactor: json['luckFactor'],
    );
  }
}

/// Weekly prediction model
class WeeklyPrediction {
  final String title;
  final String subtitle;
  final String description;
  final String moodIcon;
  final int? energyLevel;
  final int? luckFactor;

  const WeeklyPrediction({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.moodIcon,
    this.energyLevel,
    this.luckFactor,
  });

  factory WeeklyPrediction.fromJson(Map<String, dynamic> json) {
    return WeeklyPrediction(
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      description: json['description'] ?? '',
      moodIcon: json['moodIcon'] ?? '',
      energyLevel: json['energyLevel'],
      luckFactor: json['luckFactor'],
    );
  }
}

/// Monthly prediction model
class MonthlyPrediction {
  final String title;
  final String subtitle;
  final String description;
  final String moodIcon;
  final int? energyLevel;
  final int? luckFactor;

  const MonthlyPrediction({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.moodIcon,
    this.energyLevel,
    this.luckFactor,
  });

  factory MonthlyPrediction.fromJson(Map<String, dynamic> json) {
    return MonthlyPrediction(
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      description: json['description'] ?? '',
      moodIcon: json['moodIcon'] ?? '',
      energyLevel: json['energyLevel'],
      luckFactor: json['luckFactor'],
    );
  }
}

/// Transaction model for wallet
class Transaction {
  final String id;
  final String title;
  final String date;
  final double amount;
  final bool isCredit;
  final String status;
  final String? description;

  const Transaction({
    required this.id,
    required this.title,
    required this.date,
    required this.amount,
    required this.isCredit,
    required this.status,
    this.description,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      date: json['date'] ?? '',
      amount: json['amount'] ?? 0.0,
      isCredit: json['isCredit'] ?? false,
      status: json['status'] ?? '',
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'amount': amount,
      'isCredit': isCredit,
      'status': status,
      'description': description,
    };
  }
}

/// Prediction history model
class Prediction {
  final String title; // "Yesterday's Prediction", "Last Week's Prediction"
  final String date; // "December 16, 2024"
  final double accuracy; // 0.95, 0.70
  final double rating; // 5.0, 3.5
  final String description; // "Predicted financial gains..."
  final String overallRatingText; // "Excellent", "Good"
  final String actionText; // "View Details", "Read More"

  const Prediction({
    required this.title,
    required this.date,
    required this.accuracy,
    required this.rating,
    required this.description,
    required this.overallRatingText,
    required this.actionText,
  });
}
