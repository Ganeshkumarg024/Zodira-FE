import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService {
  static const String _languageKey = 'selected_language';
  static const String _defaultLanguage = 'en';

  // Supported languages
  static const Map<String, String> supportedLanguages = {
    'en': 'English',
    'hi': 'हिन्दी',
  };

  // Supported locales
  static const Map<String, Locale> supportedLocales = {
    'en': Locale('en', 'US'),
    'hi': Locale('hi', 'IN'),
  };

  // Get current language code
  static Future<String> getCurrentLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? _defaultLanguage;
  }

  // Set language
  static Future<void> setLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  // Get locale for language code
  static Locale getLocale(String languageCode) {
    return supportedLocales[languageCode] ??
        supportedLocales[_defaultLanguage]!;
  }

  // Check if language is supported
  static bool isLanguageSupported(String languageCode) {
    return supportedLanguages.containsKey(languageCode);
  }

  // Get all supported language codes
  static List<String> getSupportedLanguageCodes() {
    return supportedLanguages.keys.toList();
  }
}
