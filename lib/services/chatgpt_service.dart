import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../config/env_config.dart';
import 'package:flutter/foundation.dart';

class ChatGPTService {
  static const String _chatgptApiUrl =
      'https://api.openai.com/v1/chat/completions';
  static String get _apiKey => EnvConfig.openAiApiKey;

  // Generate predictions using ChatGPT
  static Future<String?> generatePrediction({
    required Map<String, dynamic> profileData,
    required String predictionType,
    String language = 'English',
  }) async {
    try {
      if (!EnvConfig.enableChatGPT || _apiKey.isEmpty) {
        if (kIsWeb) {
          print(
              'ChatGPTService: ChatGPT disabled or API key missing (web may require CORS/proxy).');
        } else {
          print('ChatGPTService: ChatGPT disabled or API key missing.');
        }
        return null;
      }

      print('ChatGPTService: Generating $predictionType prediction...');

      // Create the prompt based on prediction type
      final prompt =
          _buildPredictionPrompt(profileData, predictionType, language);

      final response = await http.post(
        Uri.parse(_chatgptApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: json.encode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are an expert Vedic astrologer with deep knowledge of astrology, horoscopes, and compatibility analysis. Provide accurate, insightful predictions based on astrological principles.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 1000,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final prediction = data['choices'][0]['message']['content'] as String?;
        print('ChatGPTService: Prediction generated successfully');
        return prediction;
      } else {
        print(
            'ChatGPTService: API error - ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('ChatGPTService: Error generating prediction: $e');
      return null;
    }
  }

  // Generate marriage compatibility analysis
  static Future<String?> generateMarriageCompatibility({
    required Map<String, dynamic> mainProfileData,
    required Map<String, dynamic> partnerProfileData,
    Map<String, dynamic>? groomChart,
    Map<String, dynamic>? brideChart,
    Map<String, dynamic>? gunaBreakdown,
    Map<String, dynamic>? doshaAnalysis,
    String language = 'English',
  }) async {
    try {
      if (!EnvConfig.enableChatGPT || _apiKey.isEmpty) {
        if (kIsWeb) {
          print(
              'ChatGPTService: ChatGPT disabled or API key missing (web may require CORS/proxy).');
        } else {
          print('ChatGPTService: ChatGPT disabled or API key missing.');
        }
        return null;
      }

      print('ChatGPTService: Generating marriage compatibility analysis...');

      final prompt = _buildMarriageCompatibilityPrompt(
        mainProfileData,
        partnerProfileData,
        language,
        groomChart: groomChart,
        brideChart: brideChart,
        gunaBreakdown: gunaBreakdown,
        doshaAnalysis: doshaAnalysis,
      );

      final response = await http.post(
        Uri.parse(_chatgptApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: json.encode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are an expert Vedic astrologer specializing in marriage compatibility analysis. Provide detailed, accurate compatibility insights based on astrological principles.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 1500,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final analysis = data['choices'][0]['message']['content'] as String?;
        print(
            'ChatGPTService: Marriage compatibility analysis generated successfully');
        return analysis;
      } else {
        print(
            'ChatGPTService: API error - ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('ChatGPTService: Error generating marriage compatibility: $e');
      return null;
    }
  }

  // Build prediction prompt based on type
  static String _buildPredictionPrompt(
    Map<String, dynamic> profileData,
    String predictionType,
    String language,
  ) {
    final name = profileData['name'] ?? 'User';
    final birthDate = profileData['birth_date'] ?? '';
    final birthTime = profileData['birth_time'] ?? '';
    final birthPlace = profileData['birth_place'] ?? '';
    final zodiacSign = profileData['zodiac_sign'] ?? '';

    final basePrompt = '''
Generate a detailed $predictionType astrological prediction for:

Name: $name
Birth Date: $birthDate
Birth Time: $birthTime
Birth Place: $birthPlace
Zodiac Sign: $zodiacSign

Please provide:
1. Overall outlook for the period
2. Specific predictions for key life areas (career, relationships, health, finance)
3. Favorable dates or periods
4. Challenges to watch out for
5. Remedies or suggestions
6. Overall advice

Respond in $language and maintain a professional, empathetic tone.
''';

    return basePrompt;
  }

  // Build marriage compatibility prompt
  static String _buildMarriageCompatibilityPrompt(
    Map<String, dynamic> mainProfileData,
    Map<String, dynamic> partnerProfileData,
    String language, {
    Map<String, dynamic>? groomChart,
    Map<String, dynamic>? brideChart,
    Map<String, dynamic>? gunaBreakdown,
    Map<String, dynamic>? doshaAnalysis,
  }) {
    // Treat mainProfileData as Groom and partnerProfileData as Bride by convention
    final groomName = mainProfileData['name'] ?? 'Groom';
    final groomBirthDate = mainProfileData['birth_date'] ?? '';
    final groomBirthTime = mainProfileData['birth_time'] ?? '';
    final groomBirthPlace = mainProfileData['birth_place'] ?? '';
    final groomZodiacSign = mainProfileData['zodiac_sign'] ?? '';

    final brideName = partnerProfileData['name'] ?? 'Bride';
    final brideBirthDate = partnerProfileData['birth_date'] ?? '';
    final brideBirthTime = partnerProfileData['birth_time'] ?? '';
    final brideBirthPlace = partnerProfileData['birth_place'] ?? '';
    final brideZodiacSign = partnerProfileData['zodiac_sign'] ?? '';

    String _jsonOrNote(Map<String, dynamic>? m) {
      if (m == null || m.isEmpty) return 'data not provided';
      try {
        return const JsonEncoder.withIndent('  ').convert(m);
      } catch (_) {
        return m.toString();
      }
    }

    final chartsSection = '''
Generated Chart Data
- Groom Chart (planets/positions): ${_jsonOrNote(groomChart)}
- Bride Chart (planets/positions): ${_jsonOrNote(brideChart)}
 
Traditional Matching Data
- Ashta Koota/Guna breakdown: ${_jsonOrNote(gunaBreakdown)}
- Dosha analysis: ${_jsonOrNote(doshaAnalysis)}
''';

    final prompt = '''
Role and constraints:
- Act as an expert Vedic astrology marriage-matching analyst.
- Refer only to Groom and Bride, or their names as provided.
- Do not use second-person language and do not use the word "partner".
- Use only the data provided; do not invent missing values. If an item is missing, state "data not provided".
 
Profiles
Groom:
- Name: $groomName
- Birth Date: $groomBirthDate
- Birth Time: $groomBirthTime
- Birth Place: $groomBirthPlace
- Zodiac Sign: $groomZodiacSign
 
Bride:
- Name: $brideName
- Birth Date: $brideBirthDate
- Birth Time: $brideBirthTime
- Birth Place: $brideBirthPlace
- Zodiac Sign: $brideZodiacSign
 
$chartsSection
 
Report format (use these sections and this exact order):
1) Summary
- Two to four sentences on overall compatibility and a plain-language verdict.
 
2) Ashta Koota/Guna Matching
- Total score out of 36 with brief interpretation.
- Component scores with one-line meanings: Varna, Vashya, Tara, Yoni, Graha Maitri, Gana, Bhakoot, Nadi.
- Mark any missing component as "data not provided".
 
3) Dosha Analysis
- Cover Manglik/Kuja, Nadi, Bhakoot, Rajju, Vedha, Papasamyam and other supplied doshas.
- Include severity, cancellations, and applicable conditions.
 
4) Planetary Synastry
- Key supportive and challenging interplays grounded strictly in the provided synastry/chart factors.
 
5) Strengths
- List two to five concrete positives indicated by the data.
 
6) Challenges and Mitigations
- List two to five likely friction areas with practical, tradition-consistent remedies.
 
7) Timing Indicators
- Outline favorable and sensitive windows for relationship milestones only if dasha/transit data is provided; otherwise state "data not provided".
 
8) Additional Notes
- Caveats due to missing or low-quality data and relevant cultural considerations.
 
9) Final Verdict
- Concise recommendation summarizing suitability and include a confidence level (low, medium, or high) based on data completeness and coherence.
 
Language and tone:
- Respond in $language.
- Neutral, professional tone.
- Keep claims probabilistic rather than absolute and avoid medical, legal, or financial advice.
''';

    return prompt;
  }

  // Generate horoscope chart analysis
  static Future<String?> generateHoroscopeChart({
    required Map<String, dynamic> profileData,
    String language = 'English',
  }) async {
    try {
      if (!EnvConfig.enableChatGPT || _apiKey.isEmpty) {
        if (kIsWeb) {
          print(
              'ChatGPTService: ChatGPT disabled or API key missing (web may require CORS/proxy).');
        } else {
          print('ChatGPTService: ChatGPT disabled or API key missing.');
        }
        return null;
      }

      print('ChatGPTService: Generating horoscope chart analysis...');

      final prompt = _buildHoroscopeChartPrompt(profileData, language);

      final response = await http.post(
        Uri.parse(_chatgptApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: json.encode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are an expert Vedic astrologer specializing in horoscope chart analysis and interpretation.',
            },
            {
              'role': 'user',
              'content': prompt,
            },
          ],
          'max_tokens': 1200,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final analysis = data['choices'][0]['message']['content'] as String?;
        print(
            'ChatGPTService: Horoscope chart analysis generated successfully');
        return analysis;
      } else {
        print(
            'ChatGPTService: API error - ${response.statusCode}: ${response.body}');
        return null;
      }
    } catch (e) {
      print('ChatGPTService: Error generating horoscope chart: $e');
      return null;
    }
  }

  // Build horoscope chart prompt
  static String _buildHoroscopeChartPrompt(
    Map<String, dynamic> profileData,
    String language,
  ) {
    final name = profileData['name'] ?? 'User';
    final birthDate = profileData['birth_date'] ?? '';
    final birthTime = profileData['birth_time'] ?? '';
    final birthPlace = profileData['birth_place'] ?? '';
    final zodiacSign = profileData['zodiac_sign'] ?? '';
    final moonSign = profileData['moon_sign'] ?? '';
    final nakshatra = profileData['nakshatra'] ?? '';

    final prompt = '''
Analyze the horoscope chart for:

Name: $name
Birth Date: $birthDate
Birth Time: $birthTime
Birth Place: $birthPlace
Zodiac Sign: $zodiacSign
Moon Sign: $moonSign
Nakshatra: $nakshatra

Please provide:
1. Birth chart analysis (Lagna/Rashi chart)
2. Planetary positions and their effects
3. Dasha periods and their influences
4. Yogas (auspicious combinations) present
5. Doshas (afflictions) if any
6. Career and financial prospects
7. Health indications
8. Relationship and marriage prospects
9. Spiritual inclinations
10. Overall life direction and advice

Respond in $language with detailed, professional analysis.
''';

    return prompt;
  }
}
