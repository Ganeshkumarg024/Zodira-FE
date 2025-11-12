# ZODIRA - Cosmic Predictions & Astrology App

## 📋 Table of Contents
- [Project Overview](#project-overview)
- [Key Features](#key-features)
- [Technology Stack](#technology-stack)
- [Quick Start](#quick-start)
- [Project Structure](#project-structure)
- [Architecture Overview](#architecture-overview)
- [Setup & Installation](#setup--installation)
- [Environment Configuration](#environment-configuration)
- [Development Workflow](#development-workflow)
- [API Integration](#api-integration)
- [Testing](#testing)
- [Deployment](#deployment)
- [Features Documentation](#features-documentation)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [Security & Performance](#security--performance)
- [Support](#support)
- [Changelog](#changelog)

## 🎯 Project Overview

**ZODIRA** is a comprehensive astrology and marriage matching mobile application that combines ancient Vedic astrology principles with modern technology to provide users with personalized astrological insights, marriage compatibility analysis, and spiritual guidance.

### Mission
To democratize access to authentic Vedic astrology by providing accurate, AI-powered astrological calculations and personalized predictions through an intuitive mobile experience.

### Core Objectives
- **Accurate Calculations**: Implement precise Vedic astrology algorithms for birth charts, compatibility analysis, and predictions
- **User-Centric Design**: Create an intuitive, culturally sensitive interface for astrology enthusiasts
- **Comprehensive Features**: Provide end-to-end astrology services from basic predictions to expert consultations
- **Scalable Architecture**: Build a robust, maintainable system that can grow with user demands
- **Cultural Authenticity**: Maintain the integrity of traditional Vedic astrology while making it accessible

### Target Audience
- **Primary**: Indian diaspora and astrology enthusiasts worldwide
- **Secondary**: Individuals seeking marriage compatibility analysis
- **Tertiary**: Spiritual seekers interested in Vedic wisdom and practices

### Business Model
- **Freemium**: Basic predictions and compatibility analysis free
- **Premium Features**: Detailed reports, expert consultations, advanced charts
- **Consultation Services**: Video/audio calls with certified astrologers
- **Subscription Tiers**: Monthly/annual plans for unlimited access

## ✨ Key Features

### 🔮 Core Astrology Features
- **36 Guna Marriage Matching**: Complete Vedic compatibility analysis with detailed scoring
- **Birth Chart Generation**: Rasi and Navamsa charts with planetary positions
- **Personalized Predictions**: Daily, weekly, monthly, and yearly horoscopes
- **Dosha Analysis**: Manglik, Kaal Sarp, and other dosha detection and remedies
- **Nakshatra & Planetary Analysis**: Detailed birth star and planetary influence analysis

### 💕 Marriage Compatibility
- **Comprehensive Matching**: 36-point Guna system evaluation
- **Compatibility Reports**: Detailed analysis with strengths and challenges
- **Remedial Measures**: Suggested solutions for compatibility issues
- **Historical Tracking**: Save and compare multiple compatibility analyses

### 👨‍⚕️ Expert Consultations
- **Video/Audio Calls**: Direct consultations with certified astrologers
- **Expert Network**: Verified astrologers with specialization areas
- **Booking System**: Easy scheduling and payment integration
- **Consultation History**: Access past consultation records and notes

### 📱 User Experience
- **Multi-Profile Support**: Manage profiles for family members
- **Cultural Localization**: Hindi and English language support
- **Offline Capabilities**: Core features work without internet
- **Intuitive Navigation**: Clean, astrology-themed interface

### 🤖 AI-Powered Features
- **Smart Predictions**: AI-enhanced horoscope generation
- **Personalized Insights**: Context-aware recommendations
- **Automated Analysis**: Instant chart generation and interpretation
- **Intelligent Matching**: Advanced compatibility algorithms

### 🔒 Security & Privacy
- **Secure Authentication**: Multiple login methods (OTP, Google, Facebook)
- **Data Encryption**: End-to-end encryption for sensitive data
- **Privacy Controls**: Granular permission management
- **GDPR Compliance**: Data protection and user rights

## 🚀 Quick Start

### Prerequisites
- **Flutter**: 3.8.0 or higher
- **Dart**: 2.19.0 or higher
- **Android Studio/VS Code**: With Flutter extensions
- **Git**: Version control
- **Firebase Account**: For backend services

### 1. Clone the Repository
```bash
git clone https://github.com/your-org/zodira.git
cd astrology
```

### 2. Install Flutter Dependencies
```bash
flutter pub get
```

### 3. Configure Environment
```bash
# Copy environment template
cp .env.astrology .env

# Edit .env with your configuration
# Add Firebase, API keys, etc.
```

### 4. Run the App
```bash
# For Android
flutter run

# For iOS (macOS only)
flutter run --flavor ios

# For Web
flutter run -d chrome
```

### 5. Backend Setup (Optional for local development)
```bash
# Backend runs separately - see BACKEND_API_SPECIFICATION.md
# Default API endpoint: http://localhost:8002/api/v1
```

## 🏗️ Technology Stack

### 📱 Frontend (Flutter)
```
Flutter 3.8+ with Dart SDK
├── 🏛️ Architecture: Provider Pattern + Clean Architecture
├── 🎨 UI Framework: Material Design 3
├── 🔄 State Management: Provider
├── 🌐 Networking: HTTP package with Dio
├── 📊 Charts: Syncfusion Flutter Charts
├── 🎭 Animations: Flutter Animations
├── 🔐 Authentication: Google Sign-In, OTP, Facebook
├── 💾 Storage: Shared Preferences, Secure Storage
├── 📍 Location: Geolocator, Geocoding
├── 🌐 Localization: Flutter Localizations
└── 🎨 Theming: Custom Theme System with Gradients
```

### 🚀 Backend (FastAPI + Firebase)
```
Python FastAPI with Firebase
├── 🐍 Framework: FastAPI (ASGI)
├── 📊 Validation: Pydantic v2
├── 🔐 Authentication: JWT + Firebase Auth
├── 💾 Database: Firebase Firestore (NoSQL)
├── 📦 Storage: Firebase Cloud Storage
├── 💰 Payments: Razorpay + Stripe integration
├── 🌐 APIs: External astrology APIs integration
├── 📧 Notifications: Email/SMS services
├── 🔄 Caching: Redis for performance
└── 📊 Monitoring: Prometheus metrics
```

### ☁️ Infrastructure & DevOps
```
Cloud Infrastructure
├── 🚀 Deployment: Google Cloud Run
├── 💾 Database: Firebase Firestore
├── 📦 Storage: Firebase Cloud Storage
├── 🔍 Search: Elasticsearch (future)
├── 📊 Monitoring: Firebase Analytics
├── 🔒 Security: Firebase Security Rules
└── 🔄 CI/CD: GitHub Actions
```

### 🧪 Testing & Quality
```
Testing Suite
├── 🧪 Unit Tests: Flutter test framework
├── 🔗 Integration Tests: API testing
├── 🎯 E2E Tests: Flutter integration tests
├── 📊 Coverage: Minimum 80% coverage
└── 🔍 Linting: Flutter lints, analysis_options.yaml
```

## 📁 Project Structure

```
zodira/
├── 📱 lib/                          # Flutter application code
│   ├── config/                      # App configuration
│   │   ├── constants.dart           # App constants
│   │   ├── env_config.dart          # Environment variables
│   │   └── local_config.dart        # Local configuration
│   ├── models/                      # Data models
│   │   ├── marriage_matching_models.dart
│   │   ├── person_profile.dart
│   │   ├── prediction_models.dart
│   │   └── user_profile.dart
│   ├── providers/                   # State management
│   │   ├── auth_provider.dart
│   │   ├── marriage_matching_provider.dart
│   │   ├── predictions_provider.dart
│   │   └── wallet_provider.dart
│   ├── services/                    # Business logic & API calls
│   │   ├── api_service.dart
│   │   ├── astrology_service.dart
│   │   ├── auth_service.dart
│   │   ├── chatgpt_service.dart
│   │   └── location_service.dart
│   ├── theme/                       # App theming
│   │   └── app_theme.dart
│   ├── utils/                       # Utility functions
│   ├── views/                       # UI screens
│   │   ├── auth_view.dart
│   │   ├── dashboard_view.dart
│   │   ├── marriage_matching_view.dart
│   │   └── predictions_view.dart
│   ├── widgets/                     # Reusable UI components
│   └── main.dart                    # App entry point
├── 📋 test/                         # Unit and integration tests
│   ├── marriage_matching_api_test.dart
│   ├── marriage_matching_validation_test.dart
│   └── moon_summary_mapping_test.dart
├── 📦 android/                      # Android platform code
├── 🍎 ios/                          # iOS platform code
├── 🌐 web/                          # Web platform code
├── 📄 pubspec.yaml                  # Flutter dependencies
├── 📖 README.md                     # This file
└── 🔧 analysis_options.yaml         # Code analysis rules
```

## 🏛️ Architecture Overview

### Clean Architecture Pattern
```
📱 Presentation Layer (Views)
    ↓ HTTP Requests
🔄 Application Layer (Providers/Services)
    ↓ API Calls
🚀 Domain Layer (Business Logic)
    ↓ Data Models
💾 Data Layer (API Services)
    ↓ External APIs
🌐 External Systems (Backend/Firebase)
```

### State Management Flow
```
User Interaction → View → Provider → Service → API → Backend
                      ↑           ↑         ↑
                   UI Update ← State ← Response ← Data
```

### Data Flow Architecture
```
Firebase Auth → JWT Token → API Requests → Firestore
Google/OTP Login → Persistent Session → Cached Data → Offline Mode
```

## ⚙️ Setup & Installation

### System Requirements
- **Operating System**: macOS 10.15+, Windows 10+, Ubuntu 18.04+
- **Flutter SDK**: 3.8.0 or higher
- **Dart SDK**: 2.19.0 or higher
- **Android Studio**: 2021.3.1 or higher (for Android development)
- **Xcode**: 13.0+ (for iOS development on macOS)
- **VS Code**: With Flutter and Dart extensions

### 1. Install Flutter
```bash
# Download Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable

# Add Flutter to PATH
export PATH="$PATH:`pwd`/flutter/bin"

# Verify installation
flutter doctor
```

### 2. Clone and Setup Project
```bash
# Clone repository
git clone https://github.com/your-org/zodira.git
cd astrology

# Install dependencies
flutter pub get

# Verify setup
flutter doctor
```

### 3. Configure Firebase (Required)
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in project
firebase init
```

### 4. Environment Configuration
```bash
# Copy environment template
cp .env.astrology .env

# Edit .env with your keys
# Required: Firebase config, API keys, etc.
```

### 5. Run the Application
```bash
# Debug mode
flutter run

# Release mode
flutter run --release

# Specific platform
flutter run -d android
flutter run -d ios
flutter run -d chrome
```

### Backend Setup (Optional)
```bash
# Backend runs separately
# See BACKEND_API_SPECIFICATION.md for details
# Default endpoint: http://localhost:8002/api/v1
```

## 🌍 Environment Configuration

### Environment Variables
Create a `.env` file in the project root with the following variables:

```env
# API Configuration
API_BASE_URL=http://localhost:8002/api/v1
FREE_ASTROLOGY_API_BASE_URL=https://api.vedicastroapi.com/v3
FREE_ASTROLOGY_API_KEY=your_free_astrology_api_key

# Authentication
GOOGLE_CLIENT_ID=your_google_client_id.apps.googleusercontent.com

# Feature Flags
ENABLE_REAL_ASTROLOGY=true
ENABLE_AI_PREDICTIONS=true
ENABLE_MARRIAGE_COMPATIBILITY=true
ENABLE_CACHING=true
ENABLE_PAYMENTS=true
ENABLE_ANALYTICS=false

# App Configuration
APP_VERSION=1.0.0
APP_BUILD_NUMBER=1

# OpenAI/ChatGPT
OPENAI_API_KEY=your_openai_api_key
ENABLE_CHATGPT=true

# Payment Services
RAZORPAY_KEY=your_razorpay_key
ENABLE_PAYMENTS=true

# Monitoring
SENTRY_DSN=your_sentry_dsn
ENABLE_ERROR_REPORTING=false

# Push Notifications
ONESIGNAL_APP_ID=your_onesignal_app_id
ENABLE_PUSH_NOTIFICATIONS=true
```

### Firebase Configuration
1. Create a Firebase project at https://console.firebase.google.com/
2. Enable Authentication with Google, Email/Password providers
3. Enable Firestore Database
4. Enable Cloud Storage
5. Download `google-services.json` for Android and `GoogleService-Info.plist` for iOS
6. Place files in respective platform directories

### Platform-Specific Setup

#### Android Setup
```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Add these permissions -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

    <application>
        <!-- Add Google Maps API key if using maps -->
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="your_google_maps_api_key"/>
    </application>
</manifest>
```

#### iOS Setup
```xml
<!-- ios/Runner/Info.plist -->
<dict>
    <!-- Add these keys -->
    <key>NSLocationWhenInUseUsageDescription</key>
    <string>This app needs location access for accurate astrology calculations</string>

    <key>NSCameraUsageDescription</key>
    <string>This app needs camera access for video consultations</string>

    <key>NSMicrophoneUsageDescription</key>
    <string>This app needs microphone access for audio consultations</string>
</dict>
```

## 🔗 API Integration

### Backend Communication
The Flutter app communicates with the FastAPI backend through RESTful APIs:

```dart
// Example API service structure
class ApiService {
  final String baseUrl = EnvConfig.apiBaseUrl;

  Future<MarriageMatchResult> getMarriageCompatibility(
    PersonProfile male,
    PersonProfile female,
    String language
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/marriage-matching/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'male_profile_id': male.id,
        'female_profile_id': female.id,
        'language': language,
      }),
    );

    if (response.statusCode == 200) {
      return MarriageMatchResult.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load compatibility result');
    }
  }
}
```

### Authentication Flow
```
1. User Login → Firebase Auth → JWT Token
2. Token Storage → Secure Storage
3. API Requests → Authorization Header
4. Token Refresh → Automatic renewal
```

### Data Synchronization
- **Real-time Updates**: Firebase listeners for live data
- **Offline Support**: Local caching with sync on reconnect
- **Conflict Resolution**: Server-side conflict handling
- **Data Validation**: Client and server-side validation

### Error Handling
```dart
class ApiErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is SocketException) {
      return 'No internet connection';
    } else if (error is TimeoutException) {
      return 'Request timeout';
    } else if (error is HttpException) {
      return 'Server error';
    }
    return 'Unknown error occurred';
  }
}
```

## 🧪 Testing

### Unit Tests
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/marriage_matching_api_test.dart

# Run with coverage
flutter test --coverage

# View coverage report
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### Integration Tests
```bash
# Run integration tests
flutter test integration_test/

# Run on specific device
flutter test integration_test/ -d emulator-5554
```

### Test Structure
```
test/
├── unit/                          # Unit tests
│   ├── services/                  # Service layer tests
│   ├── providers/                 # Provider tests
│   └── utils/                     # Utility function tests
├── integration/                   # Integration tests
│   ├── api_integration_test.dart  # API integration
│   └── auth_integration_test.dart # Auth flow tests
└── e2e/                          # End-to-end tests
    └── user_journey_test.dart     # Complete user flows
```

### Test Categories
- **API Tests**: Backend integration and response validation
- **UI Tests**: Widget rendering and interaction testing
- **Business Logic**: Astrology calculations and compatibility algorithms
- **State Management**: Provider state changes and persistence
- **Performance**: Loading times and memory usage

### Mock Data
```dart
// Example mock data for testing
class MockData {
  static PersonProfile get sampleProfile => PersonProfile(
    id: '1',
    name: 'John Doe',
    birthDate: DateTime(1990, 1, 1),
    birthTime: TimeOfDay(hour: 12, minute: 0),
    gender: Gender.male,
    birthPlace: 'Mumbai, India',
  );

  static MarriageMatch get sampleMatch => MarriageMatch(
    id: '1',
    maleProfile: sampleProfile,
    femaleProfile: sampleProfile.copyWith(
      name: 'Jane Doe',
      gender: Gender.female,
    ),
    totalGunas: 28,
    compatibilityPercentage: 77.8,
    gunaBreakdown: {},
  );
}
```

## 🚀 Deployment

### Android Deployment
```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended)
flutter build appbundle --release

# Install on device
flutter install --release
```

### iOS Deployment
```bash
# Build for iOS
flutter build ios --release

# Open in Xcode
open ios/Runner.xcworkspace

# Archive and distribute via Xcode
```

### Web Deployment
```bash
# Build for web
flutter build web --release

# Deploy to Firebase Hosting
firebase deploy --only hosting

# Or deploy to any static hosting service
```

### Backend Deployment
```bash
# Backend deployment (see BACKEND_API_SPECIFICATION.md)
# Deploy to Google Cloud Run or similar
```

### CI/CD Pipeline
```yaml
# .github/workflows/deploy.yml
name: Deploy to Production
on:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.8.0'
      - run: flutter pub get
      - run: flutter test

  deploy-android:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.8.0'
      - run: flutter build appbundle --release
      - uses: actions/upload-artifact@v3
        with:
          name: android-appbundle
          path: build/app/outputs/bundle/release/app-release.aab

  deploy-web:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.8.0'
      - run: flutter build web --release
      - uses: FirebaseExtended/action-hosting-deploy@v0
        with:
          repoToken: '${{ secrets.GITHUB_TOKEN }}'
          firebaseServiceAccount: '${{ secrets.FIREBASE_SERVICE_ACCOUNT }}'
          channelId: live
          projectId: astrology-prod
```

## 🔧 Development Workflow

### Branching Strategy
```
main                    # Production branch
├── develop            # Development branch
│   ├── feature/*      # Feature branches
│   ├── bugfix/*       # Bug fix branches
│   └── hotfix/*       # Hotfix branches
```

### Git Workflow
```bash
# Create feature branch
git checkout -b feature/new-marriage-matching-ui

# Make changes and commit
git add .
git commit -m "feat: add new marriage matching UI"

# Push and create PR
git push origin feature/new-marriage-matching-ui

# After review, merge to develop
git checkout develop
git merge feature/new-marriage-matching-ui
```

### Code Quality
```bash
# Run linter
flutter analyze

# Format code
flutter format lib/

# Run tests before commit
flutter test

# Check platform compatibility
flutter build apk --debug
flutter build ios --debug
```

### Commit Convention
```
feat: add new marriage compatibility feature
fix: resolve date picker validation bug
docs: update API documentation
style: format code with flutter format
refactor: restructure provider architecture
test: add unit tests for astrology service
chore: update dependencies
```

### Code Review Process
1. **Create PR**: Push feature branch and create pull request
2. **Automated Checks**: CI runs tests, linting, and builds
3. **Peer Review**: Team member reviews code changes
4. **Testing**: QA tests the feature
5. **Merge**: Approved PR merged to develop branch
6. **Release**: Regular releases from develop to main

## 🔒 Security & Performance

### Security Measures
- **Authentication**: Firebase Auth with JWT tokens
- **Data Encryption**: End-to-end encryption for sensitive data
- **API Security**: Rate limiting and request validation
- **Secure Storage**: Encrypted local storage for sensitive data
- **Certificate Pinning**: SSL certificate validation

### Performance Optimization
- **Lazy Loading**: On-demand loading of heavy components
- **Caching Strategy**: Redis caching for API responses
- **Image Optimization**: Compressed assets and lazy loading
- **Bundle Size**: Tree shaking and code splitting
- **Memory Management**: Efficient state management

### Privacy Compliance
- **GDPR Compliance**: Data protection and user rights
- **Data Minimization**: Collect only necessary user data
- **Consent Management**: Clear user consent for data usage
- **Data Retention**: Automatic data cleanup policies

### Monitoring & Analytics
- **Crash Reporting**: Sentry integration for error tracking
- **Performance Monitoring**: Firebase Performance Monitoring
- **User Analytics**: Firebase Analytics for user behavior
- **API Monitoring**: Response time and error rate tracking

## 📋 Features Documentation

### Core Features

#### 1. Marriage Compatibility Analysis
**36 Guna Vedic Matching System**
- Complete implementation of traditional Vedic compatibility analysis
- Detailed breakdown of all 8 guna categories
- Dosha analysis and remedial recommendations
- Compatibility percentage and match status
- Historical tracking of compatibility analyses

**Key Components:**
- `MarriageMatchingProvider`: State management for compatibility analysis
- `MarriageMatchingHomeView`: User interface for profile input
- `CompatibilityReportView`: Detailed results display
- `guna_calculator.py`: Backend calculation engine

#### 2. Birth Chart Analysis
**Rasi and Navamsa Charts**
- Complete birth chart generation with planetary positions
- House analysis and planetary aspects
- Nakshatra and zodiac sign calculations
- Chart visualization with traditional symbols

**Key Components:**
- `RasiChartView`: Chart display interface
- `BirthChartCalculator`: Chart calculation logic
- `ChartRenderer`: Visual chart rendering

#### 3. Personalized Predictions
**Daily, Weekly, Monthly Forecasts**
- AI-powered prediction generation
- Transit analysis against birth charts
- Lucky elements calculation (numbers, colors, directions)
- Life area specific guidance (career, love, health, finance)

**Key Components:**
- `PredictionEngine`: Core prediction logic
- `TransitAnalyzer`: Planetary transit analysis
- `LuckyCalculator`: Lucky elements computation

#### 4. Expert Consultations
**Video/Audio Calling**
- Integration with Agora/Twilio for video calls
- Astrologer availability management
- Payment processing with Razorpay/Stripe
- Consultation history and feedback

**Key Components:**
- `VideoCallService`: Video call management
- `AstrologerService`: Expert profile management
- `PaymentService`: Payment processing

### Advanced Features

#### AI-Powered Insights
- ChatGPT integration for enhanced predictions
- Personalized recommendations based on user data
- Natural language processing for user queries

#### Multi-Profile Management
- Support for family member profiles
- Profile sharing and privacy controls
- Bulk operations and profile templates

#### Offline Capabilities
- Core features work without internet
- Local caching of predictions and charts
- Sync when connection restored

#### Cultural Localization
- Hindi and English language support
- Regional astrology variations
- Cultural sensitivity in predictions

## 🔧 Troubleshooting

### Common Issues

#### Flutter Issues
**Problem**: `flutter doctor` shows errors
```bash
# Solution: Update Flutter and dependencies
flutter upgrade
flutter pub get
flutter doctor --android-licenses
```

**Problem**: Build fails with platform errors
```bash
# Clean and rebuild
flutter clean
flutter pub get
cd ios && pod install && cd ..
flutter build apk
```

#### Firebase Issues
**Problem**: Authentication not working
- Check Firebase project configuration
- Verify API keys in environment variables
- Ensure correct SHA-1 fingerprint for Android

**Problem**: Firestore permissions denied
- Check Firestore security rules
- Verify user authentication status
- Review Firebase project permissions

#### API Issues
**Problem**: Backend connection fails
```bash
# Check backend status
curl http://localhost:8002/health

# Verify environment configuration
cat .env | grep API_BASE_URL
```

**Problem**: Authentication token expired
- Implement automatic token refresh
- Clear app data and re-login
- Check token storage implementation

### Performance Issues
**Problem**: App running slow
- Enable caching in environment config
- Check for memory leaks
- Optimize image assets
- Review network request frequency

**Problem**: Large bundle size
```bash
# Analyze bundle size
flutter build apk --analyze-size
flutter build appbundle --analyze-size
```

### Testing Issues
**Problem**: Tests failing randomly
- Use proper test isolation
- Mock external dependencies
- Avoid flaky async operations
- Use deterministic test data

### FAQ

**Q: How do I add a new astrology feature?**
A: Follow the Clean Architecture pattern. Add models to `lib/models/`, create providers in `lib/providers/`, implement services in `lib/services/`, and build UI in `lib/views/`.

**Q: How do I handle different screen sizes?**
A: Use `MediaQuery` and `LayoutBuilder` for responsive design. The app uses adaptive layouts that work on phones, tablets, and web.

**Q: How do I add a new language?**
A: Add language files to `lib/l10n/` and update `LocalizationsDelegate`. The app currently supports English and Hindi.

**Q: How do I debug API calls?**
A: Use Flutter DevTools Network tab or add logging to `ApiService`. Enable debug logging in environment configuration.

**Q: How do I contribute to the project?**
A: Follow the Git workflow, create feature branches, write tests, and submit pull requests. See Contributing section for details.

## 🤝 Contributing

### Development Setup
1. Fork the repository
2. Clone your fork: `git clone https://github.com/your-username/zodira.git`
3. Create feature branch: `git checkout -b feature/new-feature`
4. Set up development environment (see Setup section)
5. Make changes and write tests
6. Run tests: `flutter test`
7. Format code: `flutter format lib/`
8. Commit changes: `git commit -m "feat: add new feature"`
9. Push to branch: `git push origin feature/new-feature`
10. Create Pull Request

### Code Standards
- **Dart**: Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- **Flutter**: Use [Flutter best practices](https://flutter.dev/docs/development/tools/formatting)
- **Git**: Use conventional commit messages
- **Testing**: Write tests for all new features
- **Documentation**: Update README and code comments

### Pull Request Process
1. **Title**: Use conventional commit format (feat:, fix:, docs:, etc.)
2. **Description**: Explain what changes and why
3. **Tests**: Ensure all tests pass
4. **Review**: Request review from team members
5. **Merge**: Squash merge after approval

### Code Review Checklist
- [ ] Code follows style guidelines
- [ ] Tests are included and passing
- [ ] Documentation is updated
- [ ] No breaking changes without migration
- [ ] Performance impact assessed
- [ ] Security implications reviewed

### Issue Reporting
- Use GitHub Issues for bug reports and feature requests
- Provide detailed steps to reproduce bugs
- Include device information and Flutter version
- Attach screenshots for UI issues

## 📊 Maintenance & Monitoring

### System Monitoring
- **Firebase Analytics**: User behavior and app performance
- **Crash Reporting**: Sentry integration for error tracking
- **Performance Monitoring**: Firebase Performance Monitoring
- **API Monitoring**: Response times and error rates

### Database Maintenance
- **Automated Backups**: Daily Firebase backups
- **Data Cleanup**: Remove expired sessions and old predictions
- **Index Optimization**: Monitor and optimize database queries
- **Storage Management**: Clean up unused files and assets

### Health Checks
```dart
// Health check endpoint
class HealthService {
  Future<Map<String, dynamic>> checkSystemHealth() async {
    return {
      'status': 'healthy',
      'timestamp': DateTime.now().toIso8601String(),
      'checks': {
        'firebase': await _checkFirebaseConnection(),
        'api': await _checkApiConnection(),
        'storage': await _checkStorageAccess(),
      }
    };
  }
}
```

### Log Management
- **Structured Logging**: Consistent log format across app
- **Log Levels**: Debug, Info, Warning, Error
- **Remote Logging**: Send logs to monitoring service
- **Log Rotation**: Automatic cleanup of old logs

### Performance Metrics
- **App Startup Time**: Monitor cold start performance
- **Memory Usage**: Track memory consumption
- **Network Requests**: Monitor API call performance
- **User Engagement**: Track feature usage patterns

## 📈 Changelog

### Version 1.0.0 (Current)
- ✅ Complete Flutter app with Material Design 3
- ✅ Firebase integration for authentication and database
- ✅ 36 Guna Vedic marriage matching system
- ✅ Birth chart generation (Rasi and Navamsa)
- ✅ Personalized daily predictions
- ✅ Expert astrologer consultation booking
- ✅ Payment integration (Razorpay)
- ✅ Multi-profile support for families
- ✅ Offline capabilities
- ✅ Hindi and English localization

### Upcoming Features (Roadmap)
- **Phase 1**: AI-enhanced predictions with ChatGPT
- **Phase 2**: Advanced dosha analysis and remedies
- **Phase 3**: Video consultation with astrologers
- **Phase 4**: Premium subscription features
- **Phase 5**: Web app optimization
- **Phase 6**: International astrology systems

### Recent Updates
- Fixed navigation issues across all views
- Standardized header components
- Enhanced date/time picker functionality
- Improved state management for marriage matching
- Added comprehensive theming system
- Implemented responsive design patterns

## 📞 Support & Contact

### Getting Help
- **Documentation**: [API Docs](https://api.zodira.com/docs)
- **GitHub Issues**: [Report Bugs](https://github.com/your-org/zodira/issues)
- **Discussions**: [Community Forum](https://github.com/your-org/zodira/discussions)

### Contact Information
- **Email**: support@zodira.com
- **Website**: https://zodira.com
- **Twitter**: [@zodira_app](https://twitter.com/zodira_app)

### Community
- **Discord**: Join our [Discord Server](https://discord.gg/zodira)
- **Reddit**: r/zodira_astrology
- **LinkedIn**: [Zodira Astrology](https://linkedin.com/company/zodira)

### Business Inquiries
- **Partnerships**: partnerships@zodira.com
- **Astrologer Applications**: astrologers@zodira.com
- **Press**: press@zodira.com

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

**Built with ❤️ for astrology enthusiasts worldwide**

*ZODIRA - Cosmic Predictions & Astrology App*
*Democratizing access to authentic Vedic astrology through modern technology*


# ZODIRA Backend Development - Power Prompts

## Prompt 1: Project Foundation and Initial Setup

You are building the backend for ZODIRA, a comprehensive Cosmic Predictions app focused on marriage matching and Vedic astrology. This is a critical foundation prompt containing all project context.

**Project Overview**: ZODIRA is a Flutter-based mobile application that provides:
- Marriage compatibility analysis using 36 Guna Vedic astrology system
- Personalized daily, weekly, monthly horoscopes
- Birth chart analysis (Rasi and Navamsa charts)
- Astrologer consultation booking
- Multi-profile support for family members

**Frontend Context**: The Flutter frontend includes:
- Models: PersonProfile, MarriageMatch, UserProfile with JSON serialization
- Providers: MarriageMatchingProvider managing state and API calls
- Services: AstrologyService handling HTTP requests with timeout and error handling
- Views: MarriageMatchingHomeView with date/time pickers, form validation
- Navigation: Bottom tab navigation with Dashboard, Predictions, Marriage Matching, Services, Profile
- Authentication: JWT-based user sessions

**Technology Stack Requirements**:
- Python 3.11+ with FastAPI framework
- SQLAlchemy ORM with PostgreSQL (SQLite for development)
- Pydantic for data validation and serialization
- JWT authentication with python-jose
- Redis for caching predictions
- Docker for containerization
- Uvicorn ASGI server

**Database Schema Requirements**:
```sql
-- Core tables needed:
users: id, email, phone, hashed_password, is_active, created_at
person_profiles: id, user_id, name, birth_date, birth_time, birth_place, latitude, longitude, gender
marriage_matches: id, male_profile_id, female_profile_id, total_gunas, compatibility_score, guna_breakdown, recommendations
predictions: id, user_id, prediction_type, content, date_generated
astrologers: id, name, experience_years, specialization, rating, consultation_fee
```

**Critical API Endpoints to Implement**:
- POST /api/v1/auth/register - User registration
- POST /api/v1/auth/login - User authentication
- GET /api/v1/users/{user_id}/profiles - Get user profiles
- POST /api/v1/users/{user_id}/profiles - Create person profile
- POST /api/v1/marriage-matching/ - Calculate compatibility
- GET /api/v1/predictions/daily/{user_id} - Daily horoscope
- POST /api/v1/consultations/ - Book astrologer consultation

**Task**: Create the initial FastAPI project structure with:
1. Project folder structure (app/, models/, routers/, services/, config/)
2. main.py with FastAPI app initialization, CORS middleware, and basic configuration
3. database.py with SQLAlchemy setup and connection handling
4. Basic models.py with User and PersonProfile SQLAlchemy models
5. config.py with environment variables and app settings
6. requirements.txt with all necessary dependencies
7. Basic health check endpoint at GET /health

Ensure the app can start with `uvicorn main:app --reload` and provides proper error handling and logging setup. Include comprehensive docstrings and type hints throughout.

---

## Prompt 2: Database Models and Core Schema Implementation

Building on Prompt 1, implement the complete database layer for ZODIRA with all required models and relationships.

**Context**: You have the basic FastAPI setup. Now create comprehensive SQLAlchemy models that align with the Flutter frontend requirements and support the complete astrology feature set.

**Requirements**:

1. **Enhanced User Management Models**:
```python
# Extend the User model with:
- email_verified: Boolean for email verification
- phone_verified: Boolean for phone verification  
- subscription_type: Enum for free/premium/pro tiers
- last_login: DateTime tracking
- preferences: JSON field for user settings
```

2. **Complete Person Profile Model**:
```python
# PersonProfile should include:
- birth_place_timezone: String for accurate calculations
- zodiac_sign: String calculated from birth details
- moon_sign: String for Vedic astrology
- nakshatra: String for birth star
- rasi_chart_data: JSON for birth chart storage
- navamsa_chart_data: JSON for secondary chart
- created_by_user_id: ForeignKey for profile ownership
- profile_type: Enum ('self', 'family_member', 'consultation')
```

3. **Marriage Compatibility Model**:
```python
# MarriageMatch comprehensive structure:
- dosha_analysis: JSON with Manglik, Kaal Sarp analysis
- guna_breakdown: JSON with all 8 guna scores detailed
- compatibility_percentage: Decimal calculated score
- match_summary: Text field for AI-generated summary  
- remedies_suggested: JSON with recommended solutions
- match_status: Enum ('excellent', 'good', 'average', 'poor')
- consultation_recommended: Boolean flag
```

4. **Prediction System Models**:
```python
# Create models for:
PredictionCache: id, user_id, prediction_type, content, generated_at, expires_at
DailyHoroscope: id, zodiac_sign, date, content, lucky_numbers, lucky_colors
WeeklyPrediction: id, user_id, week_start_date, career, love, health, finance
MonthlyForecast: id, user_id, month, year, overall_forecast, key_dates
```

5. **Astrologer and Consultation Models**:
```python
# Support astrologer booking:
Astrologer: id, name, bio, experience_years, specialization[], rating, hourly_rate, availability_schedule
Consultation: id, user_id, astrologer_id, scheduled_datetime, duration_minutes, status, meeting_link, notes
Payment: id, consultation_id, amount, currency, payment_status, transaction_id, created_at
```

**Tasks**:
1. Create models.py with all SQLAlchemy models including proper relationships
2. Add database.py enhancements with migration support  
3. Create database/migrations/ folder with Alembic setup
4. Add indexes for performance on frequently queried fields
5. Include proper foreign key constraints and cascading deletes
6. Add model methods for common operations (e.g., calculate_age, get_zodiac_sign)
7. Create database initialization script that creates tables and seed data
8. Add model validation using SQLAlchemy validators

Ensure all models support the frontend's JSON serialization requirements and include comprehensive field validation.

---

## Prompt 3: Pydantic Schemas and Request/Response Models

Building on Prompt 2, create comprehensive Pydantic schemas for API request/response validation that perfectly align with your Flutter frontend models.

**Context**: You have complete SQLAlchemy models. Now create Pydantic schemas for API data validation, serialization, and documentation that match your Flutter app's data structures.

**Requirements**:

1. **Authentication Schemas**:
```python
# User registration and login schemas:
class UserRegistration(BaseModel):
    email: EmailStr
    phone: Optional[str] = None
    password: str = Field(..., min_length=8, description="Minimum 8 characters")
    full_name: str = Field(..., min_length=2, max_length=100)
    
class UserLogin(BaseModel):
    email: EmailStr
    password: str
    
class UserResponse(BaseModel):
    id: int
    email: str
    phone: Optional[str]
    full_name: str
    subscription_type: str
    email_verified: bool
    created_at: datetime
```

2. **Person Profile Schemas**:
```python
# Match Flutter PersonProfile model exactly:
class PersonProfileCreate(BaseModel):
    name: str = Field(..., min_length=2, max_length=100)
    birth_date: date
    birth_time: Optional[time] = None
    birth_place: str = Field(..., min_length=2, max_length=200)
    latitude: Optional[float] = Field(None, ge=-90, le=90)
    longitude: Optional[float] = Field(None, ge=-180, le=180)
    gender: Literal["male", "female"]
    birth_place_timezone: Optional[str] = None

class PersonProfileResponse(PersonProfileCreate):
    id: int
    user_id: int
    zodiac_sign: Optional[str]
    moon_sign: Optional[str]
    nakshatra: Optional[str]
    created_at: datetime
```

3. **Marriage Matching Schemas**:
```python
# Complex marriage matching request/response:
class MarriageMatchingRequest(BaseModel):
    male_profile_id: int
    female_profile_id: int
    matching_type: Literal["basic", "detailed", "premium"] = "basic"
    language: Literal["english", "hindi", "tamil", "telugu"] = "english"
    
class GunaBreakdown(BaseModel):
    varna: int = Field(..., ge=0, le=1)
    vasya: int = Field(..., ge=0, le=2)  
    tara: int = Field(..., ge=0, le=3)
    yoni: int = Field(..., ge=0, le=4)
    graha_maitri: int = Field(..., ge=0, le=5)
    gana: int = Field(..., ge=0, le=6)
    bhakoot: int = Field(..., ge=0, le=7)
    nadi: int = Field(..., ge=0, le=8)

class MarriageMatchingResponse(BaseModel):
    match_id: int
    total_gunas: int = Field(..., ge=0, le=36)
    compatibility_score: float = Field(..., ge=0, le=100)
    compatibility_percentage: float = Field(..., ge=0, le=100)
    match_status: Literal["excellent", "good", "average", "poor"]
    guna_breakdown: GunaBreakdown
    dosha_analysis: Dict[str, Any]
    recommendations: List[str]
    remedies_suggested: List[Dict[str, str]]
    consultation_recommended: bool
    generated_at: datetime
```

4. **Prediction Schemas**:
```python
# Horoscope and prediction schemas:
class DailyPredictionResponse(BaseModel):
    user_id: int
    date: date
    zodiac_sign: str
    overall_prediction: str
    career: str
    love_relationships: str
    health: str
    finance: str
    lucky_numbers: List[int]
    lucky_colors: List[str]
    favorable_time: str
    avoid_time: str

class WeeklyPredictionResponse(BaseModel):
    user_id: int
    week_start_date: date
    week_end_date: date
    overall_theme: str
    career_forecast: str
    relationship_forecast: str
    health_tips: str
    financial_outlook: str
    important_dates: List[date]
    
class ConsultationRequest(BaseModel):
    astrologer_id: int
    preferred_datetime: datetime
    duration_minutes: Literal[30, 60, 90] = 30
    consultation_type: Literal["general", "marriage", "career", "health"]
    specific_questions: Optional[List[str]] = None
```

5. **Response Wrappers**:
```python
# Standard API response formats:
class APIResponse(BaseModel, Generic[T]):
    success: bool = True
    data: Optional[T] = None
    message: str = "Operation successful"
    error_code: Optional[str] = None
    timestamp: datetime = Field(default_factory=datetime.now)
    
class PaginatedResponse(BaseModel, Generic[T]):
    items: List[T]
    total_count: int
    page: int = 1
    page_size: int = 20
    total_pages: int
```

**Tasks**:
1. Create schemas/auth.py with all authentication-related schemas
2. Create schemas/profiles.py with person profile schemas  
3. Create schemas/marriage.py with marriage matching schemas
4. Create schemas/predictions.py with horoscope and prediction schemas
5. Create schemas/consultations.py with astrologer and booking schemas
6. Add comprehensive field validation with custom validators
7. Include example values in schema definitions for API documentation
8. Add schema conversion utilities (SQLAlchemy model ↔ Pydantic schema)
9. Create base response schemas for consistent API responses
10. Add error response schemas for proper error handling

Ensure all schemas include proper validation, documentation strings, and example values for OpenAPI documentation.

---

## Prompt 4: Core API Endpoints and Business Logic Implementation

Building on Prompt 3, implement the core API endpoints with comprehensive business logic for user management, profile handling, and basic marriage matching.

**Context**: You have complete database models and Pydantic schemas. Now implement the core API endpoints that your Flutter app will consume, focusing on robust error handling and business logic.

**Requirements**:

1. **Authentication Router (routers/auth.py)**:
```python
# Implement complete authentication flow:
@router.post("/register", response_model=APIResponse[UserResponse])
async def register_user(user_data: UserRegistration, db: Session = Depends(get_db)):
    # Check if user already exists by email/phone
    # Hash password using bcrypt  
    # Create user record with email verification token
    # Send verification email (implement email service)
    # Return user data without password
    
@router.post("/login", response_model=APIResponse[Dict[str, Any]])
async def login_user(credentials: UserLogin, db: Session = Depends(get_db)):
    # Verify credentials against hashed password
    # Check if user account is active and verified
    # Generate JWT access and refresh tokens
    # Update last_login timestamp
    # Return tokens and user data
    
@router.post("/refresh-token")
async def refresh_access_token(refresh_token: str):
    # Validate refresh token
    # Generate new access token
    # Return new tokens
```

2. **User Profile Router (routers/profiles.py)**:
```python
# Complete profile management:
@router.get("/users/{user_id}/profiles", response_model=APIResponse[List[PersonProfileResponse]])
async def get_user_profiles(
    user_id: int, 
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    # Verify user can access these profiles (authorization)
    # Return all profiles owned by user
    # Include calculated astrology data (zodiac_sign, etc.)
    
@router.post("/users/{user_id}/profiles", response_model=APIResponse[PersonProfileResponse])  
async def create_person_profile(
    user_id: int,
    profile_data: PersonProfileCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    # Validate user authorization
    # Calculate zodiac sign, moon sign from birth details
    # Determine nakshatra (birth star) 
    # Store latitude/longitude if not provided (geocoding service)
    # Create profile record
    # Return complete profile with calculated fields
    
@router.put("/profiles/{profile_id}")
async def update_person_profile(
    profile_id: int,
    profile_data: PersonProfileCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    # Verify profile ownership
    # Recalculate astrology data if birth details changed
    # Update record and return updated profile
```

3. **Marriage Matching Router (routers/marriage.py)**:
```python
# Core marriage matching functionality:
@router.post("/marriage-matching", response_model=APIResponse[MarriageMatchingResponse])
async def calculate_marriage_compatibility(
    request: MarriageMatchingRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    # Validate both profiles exist and user has access
    # Retrieve complete profile data including birth charts
    # Calculate 36 guna compatibility score
    # Analyze doshas (Manglik, Kaal Sarp, etc.)
    # Generate compatibility percentage and status
    # Create detailed recommendations
    # Save match result to database
    # Return comprehensive match analysis
    
@router.get("/marriage-matching/{match_id}")
async def get_marriage_match_details(
    match_id: int,
    current_user: User = Depends(get_current_user), 
    db: Session = Depends(get_db)
):
    # Verify user has access to this match
    # Return detailed match analysis
    # Include historical comparison if multiple matches exist
```

4. **Business Logic Services (services/)**:
```python
# services/astrology_service.py
class AstrologyService:
    def calculate_zodiac_sign(self, birth_date: date) -> str:
        # Calculate Western zodiac sign from birth date
        pass
        
    def calculate_moon_sign(self, birth_date: date, birth_time: time, latitude: float, longitude: float) -> str:
        # Calculate Vedic moon sign (Rasi) from birth details
        pass
        
    def calculate_nakshatra(self, birth_date: date, birth_time: time, latitude: float, longitude: float) -> str:
        # Calculate birth star (Nakshatra) from birth details  
        pass
        
    def get_guna_compatibility(self, male_profile: PersonProfile, female_profile: PersonProfile) -> dict:
        # Calculate complete 36 guna matching system
        # Return detailed breakdown of all 8 gunas
        pass

# services/auth_service.py  
class AuthService:
    def hash_password(self, password: str) -> str:
        # Hash password using bcrypt
        pass
        
    def verify_password(self, plain_password: str, hashed_password: str) -> bool:
        # Verify password against hash
        pass
        
    def create_access_token(self, data: dict, expires_delta: Optional[timedelta] = None) -> str:
        # Generate JWT access token
        pass
```

5. **Error Handling and Validation**:
```python
# utils/exceptions.py
class AuthenticationError(HTTPException):
    def __init__(self, detail: str = "Authentication failed"):
        super().__init__(status_code=401, detail=detail)

class AuthorizationError(HTTPException):  
    def __init__(self, detail: str = "Access denied"):
        super().__init__(status_code=403, detail=detail)

class ValidationError(HTTPException):
    def __init__(self, detail: str = "Validation failed"):
        super().__init__(status_code=422, detail=detail)

# Exception handlers in main.py
@app.exception_handler(AuthenticationError)
async def authentication_exception_handler(request: Request, exc: AuthenticationError):
    return JSONResponse(
        status_code=exc.status_code,
        content={"success": False, "message": exc.detail, "error_code": "AUTH_001"}
    )
```

**Tasks**:
1. Create routers/auth.py with complete authentication endpoints
2. Create routers/profiles.py with profile CRUD operations  
3. Create routers/marriage.py with marriage matching endpoint
4. Implement services/astrology_service.py with core astrology calculations
5. Implement services/auth_service.py with authentication utilities
6. Add proper dependency injection for database and current user
7. Implement comprehensive error handling and validation
8. Add logging for all API operations
9. Include rate limiting for expensive operations
10. Add unit tests for each endpoint and service method

Ensure all endpoints return consistent API response format and include proper HTTP status codes.

---

## Prompt 5: Vedic Astrology Engine and Advanced Calculations

Building on Prompt 4, implement the sophisticated Vedic astrology calculation engine that powers the marriage matching and prediction features.

**Context**: You have core API endpoints working. Now implement the advanced Vedic astrology algorithms that make ZODIRA unique, including the 36 Guna matching system, dosha analysis, and birth chart calculations.

**Requirements**:

1. **Complete 36 Guna Calculation System (services/guna_calculator.py)**:
```python
class GunaCalculator:
    def calculate_all_gunas(self, male_profile: PersonProfile, female_profile: PersonProfile) -> GunaBreakdown:
        # Implement all 8 guna calculations with detailed logic
        
    def calculate_varna_guna(self, male_nakshatra: str, female_nakshatra: str) -> int:
        # Varna (caste/social compatibility) - 1 point
        # Based on birth nakshatra classifications
        varna_map = {
            'brahmin': ['Bharani', 'Mrigashira', 'Punarvasu', 'Pushya', 'Hasta', 'Swati', 'Anuradha', 'Shravana', 'Revati'],
            'kshatriya': ['Krittika', 'Rohini', 'Ardra', 'Magha', 'Uttara Phalguni', 'Vishakha', 'Jyeshtha', 'Dhanishta', 'Uttara Bhadrapada'],
            'vaishya': ['Ashwini', 'Ashlesha', 'Purva Phalguni', 'Chitra', 'Moola', 'Uttara Ashadha', 'Shatabhisha', 'Purva Bhadrapada'],
            'shudra': ['Poorva Ashadha', 'Uttara Phalguni', 'Purva Phalguni']
        }
        # Calculate compatibility score based on varna hierarchy
        
    def calculate_vasya_guna(self, male_rasi: str, female_rasi: str) -> int:
        # Vasya (dominance/control compatibility) - 2 points  
        # Based on moon sign (rasi) relationships
        vasya_relationships = {
            'Aries': ['Leo', 'Scorpio'], 'Taurus': ['Cancer', 'Libra'],
            'Gemini': ['Virgo'], 'Cancer': ['Scorpio', 'Sagittarius'],
            # ... complete vasya mapping for all 12 rasis
        }
        
    def calculate_tara_guna(self, male_nakshatra: str, female_nakshatra: str) -> int:
        # Tara (birth star compatibility) - 3 points
        # Count nakshatra distance and apply tara rules
        nakshatra_order = ['Ashwini', 'Bharani', 'Krittika', ...] # All 27 nakshatras
        
    def calculate_yoni_guna(self, male_nakshatra: str, female_nakshatra: str) -> int:
        # Yoni (nature/animal compatibility) - 4 points
        yoni_map = {
            'horse': ['Ashwini', 'Shatabhisha'],
            'elephant': ['Bharani', 'Revati'], 
            'sheep': ['Krittika', 'Pushya'],
            # ... complete yoni mapping
        }
        
    def calculate_graha_maitri_guna(self, male_rasi_lord: str, female_rasi_lord: str) -> int:
        # Graha Maitri (planetary friendship) - 5 points
        # Based on rasi lord relationships
        planetary_friendships = {
            'Sun': {'friends': ['Moon', 'Mars', 'Jupiter'], 'enemies': ['Venus', 'Saturn']},
            'Moon': {'friends': ['Sun', 'Mercury'], 'enemies': []},
            # ... complete planetary relationship mapping
        }
        
    def calculate_gana_guna(self, male_nakshatra: str, female_nakshatra: str) -> int:
        # Gana (temperament compatibility) - 6 points
        gana_classification = {
            'deva': ['Ashwini', 'Mrigashira', 'Punarvasu', 'Pushya', 'Hasta', 'Swati', 'Anuradha', 'Shravana', 'Revati'],
            'manushya': ['Bharani', 'Rohini', 'Ardra', 'Purva Phalguni', 'Uttara Phalguni', 'Purva Ashadha', 'Uttara Ashadha', 'Purva Bhadrapada', 'Uttara Bhadrapada'],
            'rakshasa': ['Krittika', 'Ashlesha', 'Magha', 'Chitra', 'Vishakha', 'Jyeshtha', 'Moola', 'Dhanishta', 'Shatabhisha']
        }
        
    def calculate_bhakoot_guna(self, male_rasi: str, female_rasi: str) -> int:
        # Bhakoot (love and affection compatibility) - 7 points
        # Based on rasi distance rules
        
    def calculate_nadi_guna(self, male_nakshatra: str, female_nakshatra: str) -> int:
        # Nadi (health and genes compatibility) - 8 points  
        nadi_classification = {
            'aadi': ['Ashwini', 'Ardra', 'Punarvasu', 'Uttara Phalguni', 'Hasta', 'Jyeshtha', 'Moola', 'Shatabhisha', 'Purva Bhadrapada'],
            'madhya': ['Bharani', 'Mrigashira', 'Pushya', 'Purva Phalguni', 'Chitra', 'Anuradha', 'Purva Ashadha', 'Dhanishta', 'Uttara Bhadrapada'],
            'antya': ['Krittika', 'Rohini', 'Ashlesha', 'Magha', 'Swati', 'Vishakha', 'Uttara Ashadha', 'Shravana', 'Revati']
        }
```

2. **Dosha Analysis System (services/dosha_analyzer.py)**:
```python
class DoshaAnalyzer:
    def analyze_all_doshas(self, profile: PersonProfile) -> Dict[str, Any]:
        # Comprehensive dosha analysis
        return {
            'manglik_dosha': self.check_manglik_dosha(profile),
            'kaal_sarp_dosha': self.check_kaal_sarp_dosha(profile),
            'shani_dosha': self.check_shani_dosha(profile),
            'rahu_ketu_dosha': self.check_rahu_ketu_dosha(profile),
            'pitra_dosha': self.check_pitra_dosha(profile)
        }
        
    def check_manglik_dosha(self, profile: PersonProfile) -> Dict[str, Any]:
        # Calculate Manglik dosha based on Mars position
        # Mars in 1st, 2nd, 4th, 7th, 8th, 12th houses = Manglik
        mars_house = self.get_planet_house_position('Mars', profile)
        manglik_houses = [1, 2, 4, 7, 8, 12]
        
        is_manglik = mars_house in manglik_houses
        severity = self.calculate_manglik_severity(mars_house)
        remedies = self.get_manglik_remedies(severity) if is_manglik else []
        
        return {
            'present': is_manglik,
            'mars_house': mars_house,
            'severity': severity,
            'description': self.get_manglik_description(is_manglik, severity),
            'remedies': remedies,
            'marriage_impact': self.get_manglik_marriage_impact(severity)
        }
        
    def check_kaal_sarp_dosha(self, profile: PersonProfile) -> Dict[str, Any]:
        # Check if all planets are between Rahu and Ketu
        planet_positions = self.get_all_planet_positions(profile)
        rahu_position = planet_positions['Rahu']
        ketu_position = planet_positions['Ketu']
        
        # Complex logic to determine Kaal Sarp Yoga presence and type
```

3. **Birth Chart Calculator (services/chart_calculator.py)**:
```python
class BirthChartCalculator:
    def calculate_complete_birth_chart(self, profile: PersonProfile) -> Dict[str, Any]:
        # Calculate comprehensive birth chart data
        return {
            'rasi_chart': self.calculate_rasi_chart(profile),
            'navamsa_chart': self.calculate_navamsa_chart(profile),
            'planetary_positions': self.get_planetary_positions(profile),
            'house_analysis': self.analyze_houses(profile),
            'aspects': self.calculate_aspects(profile),
            'yogas': self.identify_yogas(profile)
        }
        
    def calculate_rasi_chart(self, profile: PersonProfile) -> Dict[str, Any]:
        # Calculate D1 chart (main birth chart)
        # Determine ascendant (lagna)
        # Place all 9 planets in appropriate houses
        # Calculate planetary strengths
        
    def calculate_navamsa_chart(self, profile: PersonProfile) -> Dict[str, Any]:
        # Calculate D9 chart (marriage and spiritual growth)
        # Essential for marriage compatibility
        
    def get_planetary_positions(self, profile: PersonProfile) -> Dict[str, Dict[str, Any]]:
        # Calculate exact positions of all planets
        planets = ['Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn', 'Rahu', 'Ketu']
        positions = {}
        
        for planet in planets:
            positions[planet] = {
                'sign': self.get_planet_sign(planet, profile),
                'house': self.get_planet_house(planet, profile),
                'degree': self.get_planet_degree(planet, profile),
                'nakshatra': self.get_planet_nakshatra(planet, profile),
                'retrograde': self.is_planet_retrograde(planet, profile)
            }
        return positions
```

4. **Advanced Compatibility Analysis (services/compatibility_analyzer.py)**:
```python
class CompatibilityAnalyzer:
    def generate_comprehensive_compatibility_report(self, male_profile: PersonProfile, female_profile: PersonProfile) -> Dict[str, Any]:
        # Generate detailed compatibility analysis
        guna_result = self.guna_calculator.calculate_all_gunas(male_profile, female_profile)
        male_doshas = self.dosha_analyzer.analyze_all_doshas(male_profile)  
        female_doshas = self.dosha_analyzer.analyze_all_doshas(female_profile)
        
        return {
            'overall_score': self.calculate_overall_score(guna_result, male_doshas, female_doshas),
            'guna_analysis': guna_result,
            'dosha_compatibility': self.analyze_dosha_compatibility(male_doshas, female_doshas),
            'life_aspects': self.analyze_life_aspects_compatibility(male_profile, female_profile),
            'recommendations': self.generate_recommendations(guna_result, male_doshas, female_doshas),
            'remedies': self.suggest_remedies(male_doshas, female_doshas),
            'auspicious_dates': self.calculate_auspicious_marriage_dates(male_profile, female_profile)
        }
        
    def analyze_life_aspects_compatibility(self, male_profile: PersonProfile, female_profile: PersonProfile) -> Dict[str, Any]:
        # Analyze compatibility in specific life areas
        return {
            'career_compatibility': self.analyze_career_compatibility(male_profile, female_profile),
            'financial_compatibility': self.analyze_financial_compatibility(male_profile, female_profile), 
            'children_prospects': self.analyze_children_prospects(male_profile, female_profile),
            'health_compatibility': self.analyze_health_compatibility(male_profile, female_profile),
            'emotional_compatibility': self.analyze_emotional_compatibility(male_profile, female_profile),
            'spiritual_compatibility': self.analyze_spiritual_compatibility(male_profile, female_profile)
        }
```

5. **Planetary Calculation Integration (services/ephemeris_service.py)**:
```python
class EphemerisService:
    def __init__(self):
        # Initialize Swiss Ephemeris or similar astronomical calculation library
        self.swisseph = None  # Import swisseph library
        
    def calculate_planetary_positions(self, date_time: datetime, latitude: float, longitude: float) -> Dict[str, Any]:
        # Calculate exact planetary positions using Swiss Ephemeris
        # Convert to Vedic sidereal positions (subtract Ayanamsa)
        
    def get_ayanamsa(self, date_time: datetime) -> float:
        # Calculate Lahiri Ayanamsa for sidereal calculations
        
    def calculate_house_cusps(self, date_time: datetime, latitude: float, longitude: float) -> List[float]:
        # Calculate 12 house cusp positions using Placidus or Whole Sign system
```

**Tasks**:
1. Implement services/guna_calculator.py with complete 36 guna system
2. Create services/dosha_analyzer.py with comprehensive dosha analysis
3. Build services/chart_calculator.py for birth chart calculations
4. Develop services/compatibility_analyzer.py for advanced matching
5. Integrate services/ephemeris_service.py for accurate planetary calculations
6. Add extensive nakshatra and planetary data files
7. Create utility functions for astrological conversions
8. Implement caching for expensive calculations
9. Add comprehensive unit tests for all calculations
10. Integrate with external astronomy APIs for enhanced accuracy

Focus on mathematical accuracy and traditional Vedic astrology principles while ensuring high performance.

---

## Prompt 6: Prediction Engine and Horoscope Generation

Building on Prompt 5, implement the comprehensive prediction engine that generates personalized daily, weekly, and monthly horoscopes based on individual birth charts and current planetary transits.

**Context**: You have the core Vedic astrology calculation engine. Now build the prediction system that creates personalized horoscopes by analyzing current planetary transits against individual birth charts.

**Requirements**:

1. **Prediction Engine Core (services/prediction_engine.py)**:
```python
class PredictionEngine:
    def __init__(self):
        self.transit_analyzer = TransitAnalyzer()
        self.chart_calculator = BirthChartCalculator()
        self.prediction_templates = PredictionTemplateManager()
        
    def generate_daily_prediction(self, user_profile: PersonProfile, target_date: date) -> DailyPredictionResponse:
        # Analyze current planetary transits for the target date
        current_transits = self.transit_analyzer.get_daily_transits(target_date)
        birth_chart = self.chart_calculator.get_cached_birth_chart(user_profile)
        
        # Analyze transit impacts on natal chart
        transit_impacts = self.analyze_transit_impacts(current_transits, birth_chart)
        
        # Generate predictions for different life areas
        predictions = {
            'overall': self.generate_overall_daily_prediction(transit_impacts),
            'career': self.generate_career_prediction(transit_impacts, birth_chart),
            'love_relationships': self.generate_love_prediction(transit_impacts, birth_chart),
            'health': self.generate_health_prediction(transit_impacts, birth_chart),
            'finance': self.generate_finance_prediction(transit_impacts, birth_chart)
        }
        
        # Generate lucky elements
        lucky_elements = self.calculate_daily_lucky_elements(transit_impacts, birth_chart, target_date)
        
        return DailyPredictionResponse(
            user_id=user_profile.user_id,
            date=target_date,
            zodiac_sign=user_profile.zodiac_sign,
            moon_sign=user_profile.moon_sign,
            **predictions,
            **lucky_elements,
            favorable_time=self.calculate_favorable_time(transit_impacts, target_date),
            avoid_time=self.calculate_avoid_time(transit_impacts, target_date),
            generated_at=datetime.now()
        )
        
    def generate_weekly_prediction(self, user_profile: PersonProfile, week_start: date) -> WeeklyPredictionResponse:
        # Analyze weekly transit patterns
        week_transits = self.transit_analyzer.get_weekly_transits(week_start)
        birth_chart = self.chart_calculator.get_cached_birth_chart(user_profile)
        
        # Identify major transit events during the week
        major_events = self.identify_weekly_transit_events(week_transits, birth_chart)
        
        # Generate thematic weekly guidance
        return WeeklyPredictionResponse(
            user_id=user_profile.user_id,
            week_start_date=week_start,
            week_end_date=week_start + timedelta(days=6),
            overall_theme=self.generate_weekly_theme(major_events),
            career_forecast=self.generate_weekly_career_forecast(major_events),
            relationship_forecast=self.generate_weekly_relationship_forecast(major_events),
            health_tips=self.generate_weekly_health_tips(major_events),
            financial_outlook=self.generate_weekly_financial_outlook(major_events),
            important_dates=self.identify_important_dates(major_events, week_start)
        )
        
    def generate_monthly_prediction(self, user_profile: PersonProfile, month: int, year: int) -> MonthlyPredictionResponse:
        # Analyze major monthly transits and aspects
        month_start = date(year, month, 1)
        monthly_transits = self.transit_analyzer.get_monthly_transits(month_start)
        birth_chart = self.chart_calculator.get_cached_birth_chart(user_profile)
        
        # Identify significant monthly patterns
        monthly_patterns = self.analyze_monthly_patterns(monthly_transits, birth_chart)
        
        return MonthlyPredictionResponse(
            user_id=user_profile.user_id,
            month=month,
            year=year,
            overall_forecast=self.generate_monthly_overview(monthly_patterns),
            career_highlights=self.generate_monthly_career_highlights(monthly_patterns),
            relationship_focus=self.generate_monthly_relationship_focus(monthly_patterns),
            health_guidance=self.generate_monthly_health_guidance(monthly_patterns),
            financial_trends=self.generate_monthly_financial_trends(monthly_patterns),
            spiritual_guidance=self.generate_monthly_spiritual_guidance(monthly_patterns),
            key_dates=self.identify_monthly_key_dates(monthly_patterns, month_start)
        )
```

2. **Transit Analysis System (services/transit_analyzer.py)**:
```python
class TransitAnalyzer:
    def __init__(self):
        self.ephemeris_service = EphemerisService()
        
    def get_daily_transits(self, date: date) -> Dict[str, Any]:
        # Calculate current planetary positions for the date
        datetime_noon = datetime.combine(date, time(12, 0))  # Use noon for daily calculations
        
        transit_positions = self.ephemeris_service.calculate_planetary_positions(
            datetime_noon, 0, 0  # Use global coordinates for general transits
        )
        
        # Analyze significant daily aspects
        daily_aspects = self.calculate_daily_aspects(transit_positions)
        
        # Identify void of course Moon periods
        void_moon_periods = self.calculate_void_moon_periods(date)
        
        return {
            'planetary_positions': transit_positions,
            'major_aspects': daily_aspects,
            'moon_phase': self.calculate_moon_phase(date),
            'void_moon_periods': void_moon_periods,
            'retrograde_planets': self.identify_retrograde_planets(transit_positions)
        }
        
    def analyze_transit_impacts(self, current_transits: Dict, birth_chart: Dict) -> Dict[str, Any]:
        # Analyze how current transits affect natal chart
        impacts = {}
        
        for planet, transit_position in current_transits['planetary_positions'].items():
            natal_position = birth_chart['planetary_positions'][planet]
            
            # Check for return transits (planet returning to natal position)
            if self.is_return_transit(transit_position, natal_position):
                impacts[f'{planet}_return'] = self.analyze_return_transit(planet, transit_position, natal_position)
                
            # Check for conjunctions to natal planets
            conjunctions = self.find_transit_conjunctions(transit_position, birth_chart['planetary_positions'])
            if conjunctions:
                impacts[f'{planet}_conjunctions'] = conjunctions
                
            # Check for aspects to natal planets  
            aspects = self.find_transit_aspects(transit_position, birth_chart['planetary_positions'])
            if aspects:
                impacts[f'{planet}_aspects'] = aspects
                
            # Check house transits
            transiting_house = self.get_transiting_house(transit_position, birth_chart)
            impacts[f'{planet}_house_transit'] = {
                'house': transiting_house,
                'meaning': self.get_house_transit_meaning(planet, transiting_house)
            }
            
        return impacts
        
    def calculate_daily_aspects(self, planetary_positions: Dict) -> List[Dict[str, Any]]:
        # Calculate significant aspects between transiting planets
        aspects = []
        planets = list(planetary_positions.keys())
        
        for i, planet1 in enumerate(planets):
            for planet2 in planets[i+1:]:
                aspect_angle = self.calculate_aspect_angle(
                    planetary_positions[planet1]['degree'],
                    planetary_positions[planet2]['degree']
                )
                
                if self.is_significant_aspect(aspect_angle):
                    aspects.append({
                        'planets': [planet1, planet2],
                        'aspect_type': self.classify_aspect(aspect_angle),
                        'exactness': self.calculate_aspect_exactness(aspect_angle),
                        'influence': self.get_aspect_influence(planet1, planet2, aspect_angle)
                    })
                    
        return aspects
```

3. **Prediction Template System (services/prediction_templates.py)**:
```python
class PredictionTemplateManager:
    def __init__(self):
        self.templates = self.load_prediction_templates()
        
    def load_prediction_templates(self) -> Dict[str, Dict[str, List[str]]]:
        # Load prediction templates organized by:
        # - Transit type (conjunction, square, trine, etc.)
        # - Planet combinations
        # - House influences
        # - Aspect strengths
        
        return {
            'sun_transits': {
                'career': {
                    'positive': [
                        "Your leadership qualities shine brightly today. Expect recognition from superiors.",
                        "Creative projects receive positive attention. Your unique vision inspires others.",
                        "Authority figures may offer opportunities for advancement."
                    ],
                    'challenging': [
                        "Ego conflicts may arise in professional settings. Practice humility.",
                        "Avoid making hasty decisions regarding career changes today.",
                        "Power struggles with colleagues require diplomatic handling."
                    ]
                },
                'relationships': {
                    'positive': [
                        "Your confidence attracts positive attention from others.",
                        "Romance may bloom under today's favorable solar influence.",
                        "Family relationships benefit from your warm and generous nature."
                    ],
                    'challenging': [
                        "Pride may interfere with close relationships. Stay humble.",
                        "Avoid dominating conversations or imposing your will on others.",
                        "Relationship conflicts require compromise and understanding."
                    ]
                }
            },
            'moon_transits': {
                'emotions': {
                    'positive': [
                        "Intuitive insights guide you toward emotional balance.",
                        "Nurturing energy flows naturally in all your interactions.",
                        "Past emotional patterns find healing and resolution."
                    ],
                    'challenging': [
                        "Emotional sensitivity is heightened. Practice self-care.",
                        "Mood swings may affect decision-making. Wait for clarity.",
                        "Family or domestic issues require patient handling."
                    ]
                }
            },
            'jupiter_transits': {
                'expansion': {
                    'positive': [
                        "Opportunities for growth and learning present themselves.",
                        "Legal matters and higher education receive favorable outcomes.",
                        "Spiritual insights expand your worldview significantly."
                    ]
                }
            }
            # ... extensive template system for all planets and combinations
        }
        
    def select_appropriate_template(self, transit_impact: Dict, life_area: str) -> str:
        # Select most appropriate prediction template based on:
        # - Specific planets involved
        # - Aspect type and strength
        # - House placement
        # - Overall influence (positive/challenging)
        
        planet = transit_impact.get('planet')
        aspect_type = transit_impact.get('aspect_type')
        influence_type = 'positive' if transit_impact.get('influence_score', 0) > 0 else 'challenging'
        
        template_options = self.templates.get(f'{planet}_transits', {}).get(life_area, {}).get(influence_type, [])
        
        if template_options:
            return random.choice(template_options)
        else:
            return self.generate_generic_prediction(transit_impact, life_area)
```

4. **Lucky Elements Calculator (services/lucky_calculator.py)**:
```python
class LuckyElementsCalculator:
    def calculate_daily_lucky_elements(self, transit_impacts: Dict, birth_chart: Dict, date: date) -> Dict[str, Any]:
        # Calculate daily lucky elements based on planetary influences
        
        dominant_planets = self.identify_dominant_daily_planets(transit_impacts)
        birth_chart_strengths = self.analyze_birth_chart_strengths(birth_chart)
        
        return {
            'lucky_numbers': self.calculate_lucky_numbers(dominant_planets, birth_chart_strengths, date),
            'lucky_colors': self.calculate_lucky_colors(dominant_planets, birth_chart_strengths),
            'lucky_gemstones': self.calculate_lucky_gemstones(dominant_planets),
            'lucky_directions': self.calculate_lucky_directions(dominant_planets, date),
            'lucky_time_ranges': self.calculate_lucky_time_ranges(transit_impacts, date)
        }
        
    def calculate_lucky_numbers(self, dominant_planets: List[str], birth_chart_strengths: Dict, date: date) -> List[int]:
        # Calculate lucky numbers based on:
        # - Dominant planetary influences
        # - Birth chart numerology
        # - Date numerology
        
        base_numbers = []
        
        # Planetary number associations
        planetary_numbers = {
            'Sun': [1, 10, 19, 28], 'Moon': [2, 11, 20, 29], 'Jupiter': [3, 12, 21, 30],
            'Rahu': [4, 13, 22, 31], 'Mercury': [5, 14, 23], 'Venus': [6, 15, 24],
            'Ketu': [7, 16, 25], 'Saturn': [8, 17, 26], 'Mars': [9, 18, 27]
        }
        
        for planet in dominant_planets[:3]:  # Top 3 dominant planets
            base_numbers.extend(planetary_numbers.get(planet, []))
            
        # Add birth date number
        birth_date_number = sum(int(digit) for digit in str(date.day))
        base_numbers.append(birth_date_number)
        
        # Return unique numbers, limited to 6 numbers
        return list(set(base_numbers))[:6]
        
    def calculate_lucky_colors(self, dominant_planets: List[str], birth_chart_strengths: Dict) -> List[str]:
        # Planetary color associations
        planetary_colors = {
            'Sun': ['Orange', 'Gold', 'Red'], 'Moon': ['White', 'Silver', 'Cream'],
            'Mars': ['Red', 'Coral', 'Pink'], 'Mercury': ['Green', 'Emerald'],
            'Jupiter': ['Yellow', 'Golden'], 'Venus': ['White', 'Pink', 'Light Blue'],
            'Saturn': ['Black', 'Dark Blue', 'Purple'], 'Rahu': ['Smoky Grey'],
            'Ketu': ['Brown', 'Multi-colored']
        }
        
        lucky_colors = []
        for planet in dominant_planets[:2]:  # Top 2 planets
            lucky_colors.extend(planetary_colors.get(planet, []))
            
        return list(set(lucky_colors))[:4]
```

**Tasks**:
1. Implement services/prediction_engine.py with complete prediction generation
2. Create services/transit_analyzer.py for planetary transit analysis
3. Build services/prediction_templates.py with extensive template system
4. Develop services/lucky_calculator.py for lucky elements
5. Create data files with prediction templates and planetary associations
6. Implement caching system for frequently requested predictions
7. Add prediction accuracy tracking and feedback system  
8. Create API endpoints for all prediction types
9. Implement prediction history and comparison features
10. Add comprehensive testing for prediction accuracy

Ensure predictions are personalized, meaningful, and based on genuine astrological principles.

---

## Prompt 7: External API Integrations and Consultation System

Building on Prompt 6, integrate external astrology APIs for enhanced accuracy and implement the astrologer consultation booking system with video calling capabilities.

**Context**: You have a complete prediction engine. Now integrate with external astrology APIs for improved accuracy and build the consultation system that connects users with professional astrologers.

**Requirements**:

1. **External Astrology API Integration (services/external_apis.py)**:
```python
class AstrologyAPIIntegrator:
    def __init__(self):
        self.astro_api_key = os.getenv('ASTROLOGY_API_KEY')
        self.swiss_ephemeris_api = SwissEphemerisAPI()
        self.vedic_rishi_api = VedicRishiAPI()
        self.astrosage_api = AstroSageAPI()
        
    async def get_enhanced_planetary_positions(self, birth_datetime: datetime, latitude: float, longitude: float) -> Dict[str, Any]:
        # Primary calculation using Swiss Ephemeris API
        try:
            primary_data = await self.swiss_ephemeris_api.calculate_positions(
                birth_datetime, latitude, longitude
            )
            
            # Cross-reference with Vedic Rishi API for accuracy
            vedic_data = await self.vedic_rishi_api.get_vedic_positions(
                birth_datetime, latitude, longitude
            )
            
            # Combine and validate data
            return self.merge_planetary_data(primary_data, vedic_data)
            
        except Exception as e:
            logger.error(f"External API error: {e}")
            # Fallback to local calculations
            return self.fallback_planetary_calculation(birth_datetime, latitude, longitude)
            
    async def get_precise_dasha_periods(self, birth_datetime: datetime, latitude: float, longitude: float) -> List[Dict[str, Any]]:
        # Get precise Vimshottari Dasha periods
        try:
            response = await self.vedic_rishi_api.calculate_dasha_periods(
                birth_datetime, latitude, longitude, dasha_type="vimshottari"
            )
            
            return self.format_dasha_periods(response)
            
        except Exception as e:
            logger.error(f"Dasha calculation error: {e}")
            return self.calculate_local_dasha_periods(birth_datetime, latitude, longitude)
            
    async def get_auspicious_timing(self, event_type: str, location: Dict[str, float], date_range: Dict[str, date]) -> List[Dict[str, Any]]:
        # Get auspicious timings for marriage, business launch, etc.
        try:
            response = await self.astrosage_api.get_muhurat_timings(
                event_type=event_type,
                latitude=location['latitude'],
                longitude=location['longitude'],
                start_date=date_range['start'],
                end_date=date_range['end']
            )
            
            return self.format_auspicious_timings(response)
            
        except Exception as e:
            logger.error(f"Muhurat calculation error: {e}")
            return self.calculate_local_auspicious_timings(event_type, location, date_range)

class SwissEphemerisAPI:
    def __init__(self):
        self.base_url = "https://api.swissephemeris.com/v1"
        self.session = aiohttp.ClientSession()
        
    async def calculate_positions(self, datetime_utc: datetime, latitude: float, longitude: float) -> Dict[str, Any]:
        endpoint = f"{self.base_url}/positions"
        params = {
            'datetime': datetime_utc.isoformat(),
            'latitude': latitude,
            'longitude': longitude,
            'planets': 'all',
            'system': 'sidereal',
            'ayanamsa': 'lahiri'
        }
        
        async with self.session.get(endpoint, params=params) as response:
            if response.status == 200:
                return await response.json()
            else:
                raise APIException(f"Swiss Ephemeris API error: {response.status}")

class VedicRishiAPI:
    def __init__(self):
        self.api_key = os.getenv('VEDIC_RISHI_API_KEY')
        self.base_url = "https://api.vedicrishi.com/v2"
        
    async def get_vedic_positions(self, birth_datetime: datetime, latitude: float, longitude: float) -> Dict[str, Any]:
        # Implementation for Vedic Rishi API integration
        pass
        
    async def calculate_dasha_periods(self, birth_datetime: datetime, latitude: float, longitude: float, dasha_type: str) -> Dict[str, Any]:
        # Get comprehensive Dasha calculations
        pass
```

2. **Astrologer Management System (services/astrologer_service.py)**:
```python
class AstrologerService:
    def __init__(self):
        self.video_service = VideoCallService()
        self.payment_service = PaymentService()
        
    async def get_available_astrologers(self, specialization: Optional[str] = None, date_time: Optional[datetime] = None) -> List[AstrologerResponse]:
        query = select(Astrologer).where(Astrologer.is_active == True)
        
        if specialization:
            query = query.where(Astrologer.specialization.contains([specialization]))
            
        if date_time:
            # Check availability for specific datetime
            availability_query = query.join(AstrologerAvailability).where(
                AstrologerAvailability.available_from <= date_time,
                AstrologerAvailability.available_to >= date_time + timedelta(hours=1),
                AstrologerAvailability.is_booked == False
            )
            query = availability_query
            
        astrologers = await self.db.execute(query)
        return [AstrologerResponse.from_orm(astrologer) for astrologer in astrologers.scalars()]
        
    async def book_consultation(self, booking_request: ConsultationRequest, user_id: int) -> ConsultationResponse:
        # Validate astrologer availability
        astrologer = await self.get_astrologer_by_id(booking_request.astrologer_id)
        if not astrologer:
            raise HTTPException(status_code=404, detail="Astrologer not found")
            
        # Check if slot is available
        is_available = await self.check_astrologer_availability(
            booking_request.astrologer_id,
            booking_request.preferred_datetime,
            booking_request.duration_minutes
        )
        
        if not is_available:
            raise HTTPException(status_code=400, detail="Time slot not available")
            
        # Calculate consultation fee
        total_fee = astrologer.hourly_rate * (booking_request.duration_minutes / 60)
        
        # Create payment order
        payment_order = await self.payment_service.create_consultation_payment_order(
            amount=total_fee,
            currency="INR",
            user_id=user_id,
            astrologer_id=booking_request.astrologer_id
        )
        
        # Create consultation booking (pending payment)
        consultation = Consultation(
            user_id=user_id,
            astrologer_id=booking_request.astrologer_id,
            scheduled_datetime=booking_request.preferred_datetime,
            duration_minutes=booking_request.duration_minutes,
            consultation_type=booking_request.consultation_type,
            specific_questions=booking_request.specific_questions,
            total_fee=total_fee,
            payment_order_id=payment_order['order_id'],
            status='pending_payment'
        )
        
        self.db.add(consultation)
        await self.db.commit()
        
        return ConsultationResponse(
            consultation_id=consultation.id,
            payment_order=payment_order,
            astrologer_details=AstrologerResponse.from_orm(astrologer),
            scheduled_datetime=consultation.scheduled_datetime,
            total_fee=total_fee
        )
        
    async def confirm_consultation_payment(self, consultation_id: int, payment_details: PaymentConfirmation) -> Dict[str, Any]:
        # Verify payment with payment gateway
        payment_verified = await self.payment_service.verify_consultation_payment(
            payment_details.payment_id,
            payment_details.order_id
        )
        
        if not payment_verified:
            raise HTTPException(status_code=400, detail="Payment verification failed")
            
        # Update consultation status
        consultation = await self.get_consultation_by_id(consultation_id)
        consultation.status = 'confirmed'
        consultation.payment_confirmed_at = datetime.now()
        
        # Block the time slot
        await self.block_astrologer_time_slot(
            consultation.astrologer_id,
            consultation.scheduled_datetime,
            consultation.duration_minutes
        )
        
        # Generate video call room
        video_room = await self.video_service.create_consultation_room(
            consultation_id=consultation.id,
            scheduled_datetime=consultation.scheduled_datetime,
            duration_minutes=consultation.duration_minutes
        )
        
        consultation.video_room_id = video_room['room_id']
        consultation.video_room_url = video_room['room_url']
        
        await self.db.commit()
        
        # Send confirmation notifications
        await self.send_consultation_confirmations(consultation)
        
        return {
            'consultation_confirmed': True,
            'video_room_url': consultation.video_room_url,
            'scheduled_datetime': consultation.scheduled_datetime,
            'astrologer_details': await self.get_astrologer_details(consultation.astrologer_id)
        }
```

3. **Video Call Integration (services/video_call_service.py)**:
```python
class VideoCallService:
    def __init__(self):
        self.agora_app_id = os.getenv('AGORA_APP_ID')
        self.agora_app_certificate = os.getenv('AGORA_APP_CERTIFICATE')
        self.twilio_account_sid = os.getenv('TWILIO_ACCOUNT_SID')
        self.twilio_auth_token = os.getenv('TWILIO_AUTH_TOKEN')
        
    async def create_consultation_room(self, consultation_id: int, scheduled_datetime: datetime, duration_minutes: int) -> Dict[str, Any]:
        # Create video room using Agora or Twilio
        room_name = f"consultation_{consultation_id}_{int(time.time())}"
        
        try:
            # Using Agora Video SDK
            room_details = await self.create_agora_room(room_name, duration_minutes)
            
            # Generate access tokens for user and astrologer
            user_token = self.generate_agora_token(room_name, f"user_{consultation_id}", duration_minutes * 60)
            astrologer_token = self.generate_agora_token(room_name, f"astrologer_{consultation_id}", duration_minutes * 60)
            
            return {
                'room_id': room_name,
                'room_url': f"https://yourdomain.com/consultation/{room_name}",
                'user_token': user_token,
                'astrologer_token': astrologer_token,
                'expires_at': scheduled_datetime + timedelta(minutes=duration_minutes + 15)  # 15 min buffer
            }
            
        except Exception as e:
            logger.error(f"Video room creation failed: {e}")
            # Fallback to Twilio
            return await self.create_twilio_room(room_name, duration_minutes)
            
    def generate_agora_token(self, channel_name: str, user_id: str, expiration_seconds: int) -> str:
        # Generate Agora RTC token for secure video access
        from agora_token_builder import RtcTokenBuilder
        
        privilege_expired_ts = int(time.time()) + expiration_seconds
        token = RtcTokenBuilder.build_token_with_uid(
            self.agora_app_id,
            self.agora_app_certificate,
            channel_name,
            user_id,
            RtcTokenBuilder.Role_Publisher,
            privilege_expired_ts
        )
        return token
        
    async def create_twilio_room(self, room_name: str, duration_minutes: int) -> Dict[str, Any]:
        # Twilio Video fallback implementation
        from twilio.rest import Client
        
        client = Client(self.twilio_account_sid, self.twilio_auth_token)
        
        room = client.video.rooms.create(
            unique_name=room_name,
            type='group',  # or 'peer-to-peer' for 1:1 calls
            max_participants=2
        )
        
        # Generate access tokens
        user_token = self.generate_twilio_token(f"user_{room_name}")
        astrologer_token = self.generate_twilio_token(f"astrologer_{room_name}")
        
        return {
            'room_id': room.sid,
            'room_url': f"https://yourdomain.com/consultation-twilio/{room.sid}",
            'user_token': user_token,
            'astrologer_token': astrologer_token,
            'expires_at': datetime.now() + timedelta(minutes=duration_minutes + 15)
        }
```

4. **Consultation Management APIs (routers/consultations.py)**:
```python
@router.get("/astrologers", response_model=APIResponse[List[AstrologerResponse]])
async def get_available_astrologers(
    specialization: Optional[str] = None,
    date_time: Optional[datetime] = None,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get list of available astrologers with optional filtering"""
    astrologer_service = AstrologerService(db)
    astrologers = await astrologer_service.get_available_astrologers(specialization, date_time)
    
    return APIResponse(
        success=True,
        data=astrologers,
        message=f"Found {len(astrologers)} available astrologers"
    )

@router.post("/consultations/book", response_model=APIResponse[ConsultationResponse])
async def book_consultation(
    booking_request: ConsultationRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Book a consultation with an astrologer"""
    astrologer_service = AstrologerService(db)
    consultation = await astrologer_service.book_consultation(booking_request, current_user.id)
    
    return APIResponse(
        success=True,
        data=consultation,
        message="Consultation booked successfully. Please complete payment to confirm."
    )

@router.post("/consultations/{consultation_id}/confirm-payment", response_model=APIResponse[Dict[str, Any]])
async def confirm_consultation_payment(
    consultation_id: int,
    payment_details: PaymentConfirmation,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Confirm consultation payment and finalize booking"""
    astrologer_service = AstrologerService(db)
    confirmation = await astrologer_service.confirm_consultation_payment(consultation_id, payment_details)
    
    return APIResponse(
        success=True,
        data=confirmation,
        message="Consultation confirmed successfully. Video call details sent to your email."
    )

@router.get("/consultations/{consultation_id}/video-access", response_model=APIResponse[Dict[str, Any]])
async def get_video_access_details(
    consultation_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get video call access details for consultation"""
    consultation = await db.get(Consultation, consultation_id)
    
    if not consultation:
        raise HTTPException(status_code=404, detail="Consultation not found")
    
    if consultation.user_id != current_user.id and consultation.astrologer.user_id != current_user.id:
        raise HTTPException(status_code=403, detail="Access denied")
    
    # Check if consultation is within access window (15 minutes before to 15 minutes after)
    now = datetime.now()
    access_start = consultation.scheduled_datetime - timedelta(minutes=15)
    access_end = consultation.scheduled_datetime + timedelta(minutes=consultation.duration_minutes + 15)
    
    if now < access_start or now > access_end:
        raise HTTPException(status_code=400, detail="Video access not available at this time")
    
    video_service = VideoCallService()
    access_token = video_service.generate_agora_token(
        consultation.video_room_id,
        f"user_{current_user.id}",
        3600  # 1 hour access
    )
    
    return APIResponse(
        success=True,
        data={
            'room_id': consultation.video_room_id,
            'access_token': access_token,
            'room_url': consultation.video_room_url,
            'scheduled_datetime': consultation.scheduled_datetime,
            'duration_minutes': consultation.duration_minutes
        },
        message="Video access details retrieved successfully"
    )
```

5. **Payment Integration Service (services/payment_service.py)**:
```python
class PaymentService:
    def __init__(self):
        self.razorpay_key_id = os.getenv('RAZORPAY_KEY_ID')
        self.razorpay_key_secret = os.getenv('RAZORPAY_KEY_SECRET')
        self.stripe_secret_key = os.getenv('STRIPE_SECRET_KEY')
        
        # Initialize payment clients
        import razorpay
        self.razorpay_client = razorpay.Client(auth=(self.razorpay_key_id, self.razorpay_key_secret))
        
        import stripe
        stripe.api_key = self.stripe_secret_key
        self.stripe = stripe
        
    async def create_consultation_payment_order(self, amount: float, currency: str, user_id: int, astrologer_id: int) -> Dict[str, Any]:
        """Create payment order for consultation booking"""
        try:
            # Use Razorpay for INR, Stripe for other currencies
            if currency.upper() == 'INR':
                return await self.create_razorpay_order(amount, currency, user_id, astrologer_id)
            else:
                return await self.create_stripe_payment_intent(amount, currency, user_id, astrologer_id)
                
        except Exception as e:
            logger.error(f"Payment order creation failed: {e}")
            raise HTTPException(status_code=500, detail="Payment order creation failed")
            
    async def create_razorpay_order(self, amount: float, currency: str, user_id: int, astrologer_id: int) -> Dict[str, Any]:
        """Create Razorpay order for Indian payments"""
        order_data = {
            'amount': int(amount * 100),  # Razorpay expects amount in paise
            'currency': currency,
            'receipt': f'consultation_{user_id}_{astrologer_id}_{int(time.time())}',
            'notes': {
                'user_id': str(user_id),
                'astrologer_id': str(astrologer_id),
                'service_type': 'consultation'
            }
        }
        
        order = self.razorpay_client.order.create(order_data)
        
        return {
            'order_id': order['id'],
            'amount': amount,
            'currency': currency,
            'provider': 'razorpay',
            'key_id': self.razorpay_key_id,
            'order_details': order
        }
        
    async def create_stripe_payment_intent(self, amount: float, currency: str, user_id: int, astrologer_id: int) -> Dict[str, Any]:
        """Create Stripe PaymentIntent for international payments"""
        payment_intent = self.stripe.PaymentIntent.create(
            amount=int(amount * 100),  # Stripe expects amount in cents
            currency=currency.lower(),
            metadata={
                'user_id': str(user_id),
                'astrologer_id': str(astrologer_id),
                'service_type': 'consultation'
            }
        )
        
        return {
            'payment_intent_id': payment_intent.id,
            'client_secret': payment_intent.client_secret,
            'amount': amount,
            'currency': currency,
            'provider': 'stripe'
        }
        
    async def verify_consultation_payment(self, payment_id: str, order_id: str) -> bool:
        """Verify payment completion"""
        try:
            # Check if this is Razorpay or Stripe payment
            if order_id.startswith('order_'):
                # Razorpay payment
                return await self.verify_razorpay_payment(payment_id, order_id)
            else:
                # Stripe payment
                return await self.verify_stripe_payment(payment_id)
                
        except Exception as e:
            logger.error(f"Payment verification failed: {e}")
            return False
            
    async def verify_razorpay_payment(self, payment_id: str, order_id: str) -> bool:
        """Verify Razorpay payment"""
        try:
            payment = self.razorpay_client.payment.fetch(payment_id)
            return payment['status'] == 'captured' and payment['order_id'] == order_id
        except Exception:
            return False
            
    async def verify_stripe_payment(self, payment_intent_id: str) -> bool:
        """Verify Stripe payment"""
        try:
            payment_intent = self.stripe.PaymentIntent.retrieve(payment_intent_id)
            return payment_intent.status == 'succeeded'
        except Exception:
            return False
```

6. **Notification Service (services/notification_service.py)**:
```python
class NotificationService:
    def __init__(self):
        self.email_service = EmailService()
        self.sms_service = SMSService()
        self.push_notification_service = PushNotificationService()
        
    async def send_consultation_confirmations(self, consultation: Consultation):
        """Send confirmation notifications to user and astrologer"""
        
        # Get user and astrologer details
        user = await self.get_user_by_id(consultation.user_id)
        astrologer = await self.get_astrologer_by_id(consultation.astrologer_id)
        
        # Format consultation details
        consultation_details = {
            'consultation_id': consultation.id,
            'scheduled_datetime': consultation.scheduled_datetime.strftime('%Y-%m-%d %H:%M %Z'),
            'duration': f"{consultation.duration_minutes} minutes",
            'consultation_type': consultation.consultation_type,
            'video_room_url': consultation.video_room_url,
            'total_fee': consultation.total_fee
        }
        
        # Send email confirmations
        await self.email_service.send_consultation_confirmation_to_user(
            user.email, user.full_name, astrologer.name, consultation_details
        )
        
        await self.email_service.send_consultation_booking_to_astrologer(
            astrologer.email, astrologer.name, user.full_name, consultation_details
        )
        
        # Send SMS reminders
        if user.phone:
            await self.sms_service.send_consultation_reminder(
                user.phone, consultation_details
            )
            
        # Send push notifications if user has mobile app
        await self.push_notification_service.send_consultation_confirmation(
            user.id, consultation_details
        )
        
    async def send_consultation_reminders(self, consultation: Consultation, reminder_type: str):
        """Send consultation reminders (24h, 1h, 15min before)"""
        
        user = await self.get_user_by_id(consultation.user_id)
        astrologer = await self.get_astrologer_by_id(consultation.astrologer_id)
        
        reminder_messages = {
            '24h': "Your astrology consultation is scheduled for tomorrow.",
            '1h': "Your astrology consultation starts in 1 hour.",
            '15min': "Your astrology consultation starts in 15 minutes. Click the link to join."
        }
        
        message = reminder_messages.get(reminder_type, "Consultation reminder")
        
        # Send email reminders
        await self.email_service.send_consultation_reminder(
            user.email, user.full_name, astrologer.name, message, consultation
        )
        
        # Send push notifications
        await self.push_notification_service.send_consultation_reminder(
            user.id, message, consultation.video_room_url
        )

class EmailService:
    def __init__(self):
        self.smtp_server = os.getenv('SMTP_SERVER')
        self.smtp_port = int(os.getenv('SMTP_PORT', 587))
        self.smtp_username = os.getenv('SMTP_USERNAME')
        self.smtp_password = os.getenv('SMTP_PASSWORD')
        
    async def send_consultation_confirmation_to_user(self, email: str, user_name: str, astrologer_name: str, consultation_details: Dict):
        """Send consultation confirmation email to user"""
        subject = "Astrology Consultation Confirmed - ZODIRA"
        
        html_content = f"""
        <html>
        <body>
            <h2>Consultation Confirmed!</h2>
            <p>Dear {user_name},</p>
            
            <p>Your astrology consultation has been confirmed with <strong>{astrologer_name}</strong>.</p>
            
            <h3>Consultation Details:</h3>
            <ul>
                <li><strong>Date & Time:</strong> {consultation_details['scheduled_datetime']}</li>
                <li><strong>Duration:</strong> {consultation_details['duration']}</li>
                <li><strong>Type:</strong> {consultation_details['consultation_type'].title()}</li>
                <li><strong>Amount Paid:</strong> ₹{consultation_details['total_fee']}</li>
            </ul>
            
            <h3>How to Join:</h3>
            <p>You can join the video consultation 15 minutes before the scheduled time using this link:</p>
            <a href="{consultation_details['video_room_url']}" style="background-color: #4CAF50; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px;">Join Video Call</a>
            
            <p>We'll send you reminders before your consultation.</p>
            
            <p>Best regards,<br>ZODIRA Team</p>
        </body>
        </html>
        """
        
        await self.send_html_email(email, subject, html_content)
```

**Tasks**:
1. Implement services/external_apis.py with astrology API integrations
2. Create services/astrologer_service.py for consultation management
3. Build services/video_call_service.py with Agora/Twilio integration
4. Develop services/payment_service.py with Razorpay and Stripe
5. Implement services/notification_service.py for multi-channel notifications
6. Create routers/consultations.py with all consultation endpoints
7. Add background tasks for automated reminders and follow-ups
8. Implement consultation rating and feedback system
9. Add consultation history and report generation
10. Create admin panel endpoints for astrologer management

Ensure robust error handling, payment security, and reliable video call functionality.

---

## Prompt 8: Authentication, Security, and Performance Optimization

Building on Prompt 7, implement comprehensive authentication, security measures, and performance optimizations including caching, rate limiting, and database optimization.

**Context**: You have a complete astrology backend with external integrations. Now secure the application with proper authentication, implement performance optimizations, and add comprehensive security measures.

**Requirements**:

1. **Advanced Authentication System (services/auth_service.py)**:
```python
class AuthService:
    def __init__(self):
        self.redis_client = redis.Redis(host='localhost', port=6379, decode_responses=True)
        self.secret_key = os.getenv('JWT_SECRET_KEY')
        self.algorithm = "HS256"
        self.access_token_expire_minutes = 30
        self.refresh_token_expire_days = 30
        
    async def register_user(self, user_data: UserRegistration, db: Session) -> Dict[str, Any]:
        """Register new user with email verification"""
        
        # Check if user already exists
        existing_user = db.query(User).filter(
            or_(User.email == user_data.email, User.phone == user_data.phone)
        ).first()
        
        if existing_user:
            if existing_user.email == user_data.email:
                raise HTTPException(status_code=400, detail="Email already registered")
            else:
                raise HTTPException(status_code=400, detail="Phone number already registered")
        
        # Hash password with bcrypt
        hashed_password = self.hash_password(user_data.password)
        
        # Create user record
        user = User(
            email=user_data.email,
            phone=user_data.phone,
            full_name=user_data.full_name,
            hashed_password=hashed_password,
            is_active=True,
            email_verified=False,
            phone_verified=False,
            subscription_type='free',
            created_at=datetime.now()
        )
        
        db.add(user)
        db.commit()
        db.refresh(user)
        
        # Generate email verification token
        verification_token = self.generate_verification_token(user.email)
        await self.redis_client.setex(
            f"email_verification:{verification_token}", 
            86400,  # 24 hours
            user.id
        )
        
        # Send verification email
        notification_service = NotificationService()
        await notification_service.send_email_verification(user.email, user.full_name, verification_token)
        
        return {
            'user_id': user.id,
            'email': user.email,
            'message': 'Registration successful. Please verify your email.',
            'verification_required': True
        }
        
    async def authenticate_user(self, credentials: UserLogin, db: Session) -> Dict[str, Any]:
        """Authenticate user and generate JWT tokens"""
        
        user = db.query(User).filter(User.email == credentials.email).first()
        
        if not user or not self.verify_password(credentials.password, user.hashed_password):
            # Log failed login attempt
            await self.log_failed_login(credentials.email)
            raise HTTPException(status_code=401, detail="Invalid email or password")
        
        if not user.is_active:
            raise HTTPException(status_code=403, detail="Account is deactivated")
        
        # Check for too many failed attempts
        failed_attempts = await self.get_failed_login_attempts(credentials.email)
        if failed_attempts >= 5:
            raise HTTPException(status_code=429, detail="Too many failed attempts. Try again later.")
        
        # Generate JWT tokens
        access_token = self.create_access_token({"sub": str(user.id), "email": user.email})
        refresh_token = self.create_refresh_token({"sub": str(user.id)})
        
        # Store refresh token in Redis
        await self.redis_client.setex(
            f"refresh_token:{user.id}",
            self.refresh_token_expire_days * 86400,
            refresh_token
        )
        
        # Update last login
        user.last_login = datetime.now()
        db.commit()
        
        # Clear failed login attempts
        await self.clear_failed_login_attempts(credentials.email)
        
        return {
            'access_token': access_token,
            'refresh_token': refresh_token,
            'token_type': 'bearer',
            'expires_in': self.access_token_expire_minutes * 60,
            'user': UserResponse.from_orm(user)
        }
        
    async def verify_email(self, token: str, db: Session) -> Dict[str, Any]:
        """Verify user email with token"""
        
        user_id = await self.redis_client.get(f"email_verification:{token}")
        if not user_id:
            raise HTTPException(status_code=400, detail="Invalid or expired verification token")
        
        user = db.get(User, int(user_id))
        if not user:
            raise HTTPException(status_code=404, detail="User not found")
        
        user.email_verified = True
        user.email_verified_at = datetime.now()
        db.commit()
        
        # Delete verification token
        await self.redis_client.delete(f"email_verification:{token}")
        
        return {
            'message': 'Email verified successfully',
            'user': UserResponse.from_orm(user)
        }
        
    async def refresh_access_token(self, refresh_token: str, db: Session) -> Dict[str, Any]:
        """Generate new access token using refresh token"""
        
        try:
            payload = jwt.decode(refresh_token, self.secret_key, algorithms=[self.algorithm])
            user_id = payload.get("sub")
            
            if not user_id:
                raise HTTPException(status_code=401, detail="Invalid refresh token")
                
            # Verify refresh token exists in Redis
            stored_token = await self.redis_client.get(f"refresh_token:{user_id}")
            if stored_token != refresh_token:
                raise HTTPException(status_code=401, detail="Invalid refresh token")
            
            user = db.get(User, int(user_id))
            if not user or not user.is_active:
                raise HTTPException(status_code=401, detail="User not found or inactive")
            
            # Generate new access token
            new_access_token = self.create_access_token({"sub": user_id, "email": user.email})
            
            return {
                'access_token': new_access_token,
                'token_type': 'bearer',
                'expires_in': self.access_token_expire_minutes * 60
            }
            
        except jwt.JWTError:
            raise HTTPException(status_code=401, detail="Invalid refresh token")

    def create_access_token(self, data: dict) -> str:
        """Create JWT access token"""
        to_encode = data.copy()
        expire = datetime.utcnow() + timedelta(minutes=self.access_token_expire_minutes)
        to_encode.update({"exp": expire, "type": "access"})
        
        encoded_jwt = jwt.encode(to_encode, self.secret_key, algorithm=self.algorithm)
        return encoded_jwt
        
    def create_refresh_token(self, data: dict) -> str:
        """Create JWT refresh token"""
        to_encode = data.copy()
        expire = datetime.utcnow() + timedelta(days=self.refresh_token_expire_days)
        to_encode.update({"exp": expire, "type": "refresh"})
        
        encoded_jwt = jwt.encode(to_encode, self.secret_key, algorithm=self.algorithm)
        return encoded_jwt
```

2. **Rate Limiting and Security Middleware (middleware/security.py)**:
```python
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded
from starlette.middleware.base import BaseHTTPMiddleware
from starlette.requests import Request
from starlette.responses import JSONResponse

# Rate limiter instance
limiter = Limiter(key_func=get_remote_address)

class SecurityMiddleware(BaseHTTPMiddleware):
    """Custom security middleware for additional protection"""
    
    async def dispatch(self, request: Request, call_next):
        # Security headers
        response = await call_next(request)
        
        # Add security headers
        response.headers["X-Content-Type-Options"] = "nosniff"
        response.headers["X-Frame-Options"] = "DENY"
        response.headers["X-XSS-Protection"] = "1; mode=block"
        response.headers["Strict-Transport-Security"] = "max-age=31536000; includeSubDomains"
        response.headers["Referrer-Policy"] = "strict-origin-when-cross-origin"
        response.headers["Content-Security-Policy"] = "default-src 'self'"
        
        return response

class IPWhitelistMiddleware(BaseHTTPMiddleware):
    """IP whitelist middleware for admin endpoints"""
    
    def __init__(self, app, whitelist: List[str] = None):
        super().__init__(app)
        self.whitelist = whitelist or []
        
    async def dispatch(self, request: Request, call_next):
        # Check if this is an admin endpoint
        if request.url.path.startswith("/admin/"):
            client_ip = get_remote_address(request)
            
            if self.whitelist and client_ip not in self.whitelist:
                return JSONResponse(
                    status_code=403,
                    content={"success": False, "message": "Access denied from this IP address"}
                )
        
        response = await call_next(request)
        return response

# Rate limiting decorators for different endpoint types
def rate_limit_auth():
    """Rate limit for authentication endpoints"""
    return limiter.limit("5/minute")

def rate_limit_api():
    """Rate limit for general API endpoints"""
    return limiter.limit("100/minute")

def rate_limit_expensive():
    """Rate limit for expensive operations like compatibility calculations"""
    return limiter.limit("10/minute")

def rate_limit_consultation():
    """Rate limit for consultation bookings"""
    return limiter.limit("3/hour")

# Apply rate limits to routers
@router.post("/auth/login")
@rate_limit_auth()
async def login_endpoint(request: Request, credentials: UserLogin, db: Session = Depends(get_db)):
    # Login implementation with rate limiting
    pass

@router.post("/marriage-matching")
@rate_limit_expensive()  
async def marriage_matching_endpoint(request: Request, matching_request: MarriageMatchingRequest, db: Session = Depends(get_db)):
    # Marriage matching with rate limiting
    pass
```

3. **Caching Strategy Implementation (services/cache_service.py)**:
```python
class CacheService:
    def __init__(self):
        self.redis_client = redis.Redis(host='localhost', port=6379, decode_responses=True)
        self.default_ttl = 3600  # 1 hour
        
    async def get_or_set_birth_chart(self, profile_id: int, calculator_func) -> Dict[str, Any]:
        """Cache birth chart calculations"""
        cache_key = f"birth_chart:{profile_id}"
        
        # Try to get from cache
        cached_data = await self.redis_client.get(cache_key)
        if cached_data:
            return json.loads(cached_data)
        
        # Calculate and cache
        birth_chart = await calculator_func()
        await self.redis_client.setex(
            cache_key,
            86400,  # 24 hours for birth charts
            json.dumps(birth_chart, default=str)
        )
        
        return birth_chart
        
    async def get_or_set_daily_prediction(self, user_id: int, date: str, generator_func) -> Dict[str, Any]:
        """Cache daily predictions"""
        cache_key = f"daily_prediction:{user_id}:{date}"
        
        cached_data = await self.redis_client.get(cache_key)
        if cached_data:
            return json.loads(cached_data)
        
        prediction = await generator_func()
        await self.redis_client.setex(
            cache_key,
            43200,  # 12 hours for daily predictions  
            json.dumps(prediction, default=str)
        )
        
        return prediction
        
    async def get_or_set_compatibility_result(self, male_profile_id: int, female_profile_id: int, calculator_func) -> Dict[str, Any]:
        """Cache compatibility calculations"""
        # Create consistent cache key regardless of parameter order
        profile_ids = sorted([male_profile_id, female_profile_id])
        cache_key = f"compatibility:{profile_ids[0]}:{profile_ids[1]}"
        
        cached_data = await self.redis_client.get(cache_key)
        if cached_data:
            return json.loads(cached_data)
        
        compatibility = await calculator_func()
        await self.redis_client.setex(
            cache_key,
            604800,  # 7 days for compatibility results
            json.dumps(compatibility, default=str)
        )
        
        return compatibility
        
    async def invalidate_user_cache(self, user_id: int):
        """Invalidate all cache entries for a user when profile changes"""
        patterns = [
            f"daily_prediction:{user_id}:*",
            f"birth_chart:*",  # Need to check profile ownership
            f"compatibility:*"  # Need to check if user's profiles are involved
        ]
        
        for pattern in patterns:
            keys = await self.redis_client.keys(pattern)
            if keys:
                await self.redis_client.delete(*keys)
                
    async def cache_planetary_positions(self, date_key: str, positions: Dict[str, Any]):
        """Cache daily planetary positions for reuse across users"""
        cache_key = f"planetary_positions:{date_key}"
        await self.redis_client.setex(
            cache_key,
            86400,  # 24 hours
            json.dumps(positions, default=str)
        )
        
    async def get_cached_planetary_positions(self, date_key: str) -> Optional[Dict[str, Any]]:
        """Get cached planetary positions"""
        cache_key = f"planetary_positions:{date_key}"
        cached_data = await self.redis_client.get(cache_key)
        return json.loads(cached_data) if cached_data else None

# Caching decorators
def cache_result(ttl: int = 3600, key_prefix: str = ""):
    """Decorator to cache function results"""
    def decorator(func):
        @wraps(func)
        async def wrapper(*args, **kwargs):
            # Generate cache key from function name and arguments
            cache_key = f"{key_prefix}:{func.__name__}:" + hashlib.md5(
                str(args + tuple(kwargs.items())).encode()
            ).hexdigest()
            
            cache_service = CacheService()
            cached_result = await cache_service.redis_client.get(cache_key)
            
            if cached_result:
                return json.loads(cached_result)
            
            result = await func(*args, **kwargs)
            await cache_service.redis_client.setex(
                cache_key,
                ttl,
                json.dumps(result, default=str)
            )
            
            return result
        return wrapper
    return decorator

# Usage example
@cache_result(ttl=86400, key_prefix="astrology")
async def calculate_expensive_astrology_data(birth_date: date, birth_time: time, latitude: float, longitude: float):
    # Expensive calculation that should be cached
    pass
```

4. **Database Optimization (database/optimization.py)**:
```python
class DatabaseOptimizer:
    """Database optimization utilities"""
    
    @staticmethod
    def add_performance_indexes(engine):
        """Add performance indexes for common queries"""
        with engine.connect() as conn:
            # User profile lookups
            conn.execute(text("""
                CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
                CREATE INDEX IF NOT EXISTS idx_users_phone ON users(phone);
                CREATE INDEX IF NOT EXISTS idx_users_active ON users(is_active) WHERE is_active = true;
            """))
            
            # Person profile queries
            conn.execute(text("""
                CREATE INDEX IF NOT EXISTS idx_person_profiles_user_id ON person_profiles(user_id);
                CREATE INDEX IF NOT EXISTS idx_person_profiles_birth_date ON person_profiles(birth_date);
                CREATE INDEX IF NOT EXISTS idx_person_profiles_zodiac ON person_profiles(zodiac_sign);
            """))
            
            # Marriage matching queries
            conn.execute(text("""
                CREATE INDEX IF NOT EXISTS idx_marriage_matches_profiles ON marriage_matches(male_profile_id, female_profile_id);
                CREATE INDEX IF NOT EXISTS idx_marriage_matches_score ON marriage_matches(compatibility_score DESC);
                CREATE INDEX IF NOT EXISTS idx_marriage_matches_created ON marriage_matches(created_at DESC);
            """))
            
            # Consultation queries
            conn.execute(text("""
                CREATE INDEX IF NOT EXISTS idx_consultations_user ON consultations(user_id, scheduled_datetime);
                CREATE INDEX IF NOT EXISTS idx_consultations_astrologer ON consultations(astrologer_id, scheduled_datetime);
                CREATE INDEX IF NOT EXISTS idx_consultations_status ON consultations(status);
            """))
            
            # Prediction cache queries
            conn.execute(text("""
                CREATE INDEX IF NOT EXISTS idx_predictions_user_date ON predictions(user_id, prediction_date);
                CREATE INDEX IF NOT EXISTS idx_predictions_expires ON predictions(expires_at) WHERE expires_at IS NOT NULL;
            """))
            
    @staticmethod
    def setup_connection_pooling(database_url: str) -> Engine:
        """Setup optimized database connection pooling"""
        return create_engine(
            database_url,
            pool_size=20,  # Number of connections to maintain in pool
            max_overflow=30,  # Additional connections beyond pool_size
            pool_pre_ping=True,  # Validate connections before use
            pool_recycle=3600,  # Recycle connections every hour
            echo=False,  # Set to True for SQL debugging
            connect_args={
                "options": "-c timezone=utc"  # Set UTC timezone
            }
        )
        
    @staticmethod
    async def optimize_query_performance(db: Session):
        """Apply query-level optimizations"""
        # Set optimal PostgreSQL parameters for the session
        db.execute(text("SET work_mem = '256MB'"))  # Increase work memory for complex queries
        db.execute(text("SET random_page_cost = 1.1"))  # Optimize for SSD storage
        
# Query optimization utilities
def paginate_query(query, page: int = 1, page_size: int = 20):
    """Add pagination to SQLAlchemy queries"""
    offset = (page - 1) * page_size
    return query.offset(offset).limit(page_size)

def optimize_compatibility_query(db: Session, user_id: int, limit: int = 10):
    """Optimized query for user's compatibility matches"""
    return db.query(MarriageMatch).join(
        PersonProfile, 
        or_(
            MarriageMatch.male_profile_id == PersonProfile.id,
            MarriageMatch.female_profile_id == PersonProfile.id
        )
    ).filter(
        PersonProfile.user_id == user_id
    ).options(
        selectinload(MarriageMatch.male_profile),
        selectinload(MarriageMatch.female_profile)
    ).order_by(
        MarriageMatch.compatibility_score.desc()
    ).limit(limit)
```

5. **Background Task Management (services/background_tasks.py)**:
```python
from celery import Celery
from celery.schedules import crontab

# Initialize Celery
celery_app = Celery(
    "zodira_tasks",
    broker="redis://localhost:6379/1",
    backend="redis://localhost:6379/1",
    include=["services.background_tasks"]
)

# Celery configuration
celery_app.conf.update(
    task_serializer='json',
    accept_content=['json'],
    result_serializer='json',
    timezone='UTC',
    enable_utc=True,
    beat_schedule={
        # Send consultation reminders
        'send-consultation-reminders': {
            'task': 'services.background_tasks.send_consultation_reminders',
            'schedule': crontab(minute='*/15'),  # Every 15 minutes
        },
        # Generate daily predictions for all users
        'generate-daily-predictions': {
            'task': 'services.background_tasks.generate_daily_predictions',
            'schedule': crontab(hour=0, minute=0),  # Daily at midnight
        },
        # Clean expired cache entries
        'cleanup-expired-cache': {
            'task': 'services.background_tasks.cleanup_expired_cache',
            'schedule': crontab(hour=2, minute=0),  # Daily at 2 AM
        },
        # Update planetary positions cache
        'update-planetary-positions': {
            'task': 'services.background_tasks.update_planetary_positions',
            'schedule': crontab(hour=0, minute=30),  # Daily at 12:30 AM
        }
    }
)

@celery_app.task(bind=True, max_retries=3)
def send_consultation_reminders(self):
    """Background task to send consultation reminders"""
    try:
        from services.notification_service import NotificationService
        from models import Consultation
        
        now = datetime.now()
        
        # Find consultations that need reminders
        # 24 hour reminder
        consultations_24h = db.query(Consultation).filter(
            Consultation.scheduled_datetime.between(
                now + timedelta(hours=23, minutes=45),
                now + timedelta(hours=24, minutes=15)
            ),
            Consultation.status == 'confirmed',
            Consultation.reminder_24h_sent == False
        ).all()
        
        # 1 hour reminder
        consultations_1h = db.query(Consultation).filter(
            Consultation.scheduled_datetime.between(
                now + timedelta(minutes=45),
                now + timedelta(hours=1, minutes=15)
            ),
            Consultation.status == 'confirmed',
            Consultation.reminder_1h_sent == False
        ).all()
        
        # 15 minute reminder
        consultations_15m = db.query(Consultation).filter(
            Consultation.scheduled_datetime.between(
                now + timedelta(minutes=10),
                now + timedelta(minutes=20)
            ),
            Consultation.status == 'confirmed',
            Consultation.reminder_15m_sent == False
        ).all()
        
        notification_service = NotificationService()
        
        # Send reminders
        for consultation in consultations_24h:
            await notification_service.send_consultation_reminders(consultation, '24h')
            consultation.reminder_24h_sent = True
            
        for consultation in consultations_1h:
            await notification_service.send_consultation_reminders(consultation, '1h')
            consultation.reminder_1h_sent = True
            
        for consultation in consultations_15m:
            await notification_service.send_consultation_reminders(consultation, '15min')
            consultation.reminder_15m_sent = True
            
        db.commit()
        
        return f"Sent {len(consultations_24h) + len(consultations_1h) + len(consultations_15m)} reminders"
        
    except Exception as exc:
        logger.error(f"Consultation reminder task failed: {exc}")
        raise self.retry(countdown=300, exc=exc)  # Retry after 5 minutes

@celery_app.task(bind=True)
def generate_daily_predictions(self):
    """Generate daily predictions for all active users"""
    try:
        from services.prediction_engine import PredictionEngine
        from models import User, PersonProfile
        
        today = date.today()
        prediction_engine = PredictionEngine()
        
        # Get all active users with profiles
        users_with_profiles = db.query(User).join(PersonProfile).filter(
            User.is_active == True,
            User.subscription_type.in_(['free', 'premium', 'pro'])
        ).distinct().all()
        
        predictions_generated = 0
        
        for user in users_with_profiles:
            # Get user's primary profile (first created)
            primary_profile = db.query(PersonProfile).filter(
                PersonProfile.user_id == user.id
            ).order_by(PersonProfile.created_at).first()
            
            if primary_profile:
                try:
                    # Generate daily prediction
                    prediction = await prediction_engine.generate_daily_prediction(
                        primary_profile, today
                    )
                    
                    # Store in cache
                    cache_service = CacheService()
                    await cache_service.cache_daily_prediction(
                        user.id, today.isoformat(), prediction
                    )
                    
                    predictions_generated += 1
                    
                except Exception as e:
                    logger.error(f"Failed to generate prediction for user {user.id}: {e}")
                    
        return f"Generated {predictions_generated} daily predictions"
        
    except Exception as exc:
        logger.error(f"Daily prediction generation failed: {exc}")
        raise exc

@celery_app.task
def cleanup_expired_cache():
    """Clean up expired cache entries and orphaned data"""
    try:
        cache_service = CacheService()
        redis_client = cache_service.redis_client
        
        # Clean up expired predictions
        expired_keys = []
        
        # Scan for prediction keys
        for key in redis_client.scan_iter(match="daily_prediction:*"):
            ttl = redis_client.ttl(key)
            if ttl == -1:  # No expiry set
                expired_keys.append(key)
            elif ttl == -2:  # Key expired
                expired_keys.append(key)
                
        # Delete expired keys
        if expired_keys:
            redis_client.delete(*expired_keys)
            
        # Clean up old compatibility results (older than 30 days)
        old_matches = db.query(MarriageMatch).filter(
            MarriageMatch.created_at < datetime.now() - timedelta(days=30)
        ).count()
        
        if old_matches > 10000:  # If too many old records, clean some
            db.query(MarriageMatch).filter(
                MarriageMatch.created_at < datetime.now() - timedelta(days=90)
            ).delete()
            db.commit()
            
        return f"Cleaned {len(expired_keys)} cache keys and {old_matches} old records"
        
    except Exception as exc:
        logger.error(f"Cache cleanup failed: {exc}")
        raise exc

@celery_app.task
def update_planetary_positions():
    """Update cached planetary positions for today"""
    try:
        from services.ephemeris_service import EphemerisService
        
        today = date.today()
        ephemeris_service = EphemerisService()
        
        # Calculate planetary positions for today (noon UTC)
        today_noon = datetime.combine(today, time(12, 0))
        positions = await ephemeris_service.calculate_planetary_positions(
            today_noon, 0, 0  # Global coordinates
        )
        
        # Cache for the day
        cache_service = CacheService()
        await cache_service.cache_planetary_positions(
            today.isoformat(), positions
        )
        
        return f"Updated planetary positions for {today}"
        
    except Exception as exc:
        logger.error(f"Planetary position update failed: {exc}")
        raise exc
```

6. **Security Configuration and Monitoring (config/security.py)**:
```python
class SecurityConfig:
    """Security configuration and monitoring"""
    
    def __init__(self):
        self.failed_login_threshold = 5
        self.lockout_duration_minutes = 30
        self.password_min_length = 8
        self.password_require_uppercase = True
        self.password_require_lowercase = True
        self.password_require_numbers = True
        self.password_require_special = True
        
    def validate_password_strength(self, password: str) -> Dict[str, Any]:
        """Validate password meets security requirements"""
        issues = []
        
        if len(password) < self.password_min_length:
            issues.append(f"Password must be at least {self.password_min_length} characters long")
            
        if self.password_require_uppercase and not any(c.isupper() for c in password):
            issues.append("Password must contain at least one uppercase letter")
            
        if self.password_require_lowercase and not any(c.islower() for c in password):
            issues.append("Password must contain at least one lowercase letter")
            
        if self.password_require_numbers and not any(c.isdigit() for c in password):
            issues.append("Password must contain at least one number")
            
        if self.password_require_special and not any(c in "!@#$%^&*()_+-=[]{}|;:,.<>?" for c in password):
            issues.append("Password must contain at least one special character")
            
        # Check against common passwords
        if password.lower() in self.get_common_passwords():
            issues.append("Password is too common")
            
        return {
            'valid': len(issues) == 0,
            'issues': issues,
            'strength_score': self.calculate_password_strength(password)
        }
        
    def get_common_passwords(self) -> List[str]:
        """List of common passwords to reject"""
        return [
            'password', '123456', '123456789', 'qwerty', 'abc123',
            'password123', 'admin', 'letmein', 'welcome', 'monkey'
        ]
        
    def calculate_password_strength(self, password: str) -> int:
        """Calculate password strength score (0-100)"""
        score = 0
        
        # Length bonus
        score += min(len(password) * 2, 20)
        
        # Character variety bonus
        if any(c.isupper() for c in password):
            score += 10
        if any(c.islower() for c in password):
            score += 10
        if any(c.isdigit() for c in password):
            score += 10
        if any(c in "!@#$%^&*()_+-=[]{}|;:,.<>?" for c in password):
            score += 15
            
        # Uniqueness bonus (non-repeating characters)
        unique_chars = len(set(password))
        score += min(unique_chars * 2, 25)
        
        return min(score, 100)

class SecurityMonitor:
    """Monitor security events and suspicious activities"""
    
    def __init__(self):
        self.redis_client = redis.Redis(host='localhost', port=6379, decode_responses=True)
        
    async def log_security_event(self, event_type: str, user_id: Optional[int], ip_address: str, details: Dict[str, Any]):
        """Log security events for monitoring"""
        event = {
            'timestamp': datetime.now().isoformat(),
            'event_type': event_type,
            'user_id': user_id,
            'ip_address': ip_address,
            'details': details
        }
        
        # Store in Redis with expiration
        await self.redis_client.lpush(
            'security_events',
            json.dumps(event)
        )
        
        # Keep only last 10000 events
        await self.redis_client.ltrim('security_events', 0, 9999)
        
        # Alert on suspicious patterns
        if event_type in ['failed_login', 'suspicious_access', 'rate_limit_exceeded']:
            await self.check_suspicious_activity(ip_address, event_type)
            
    async def check_suspicious_activity(self, ip_address: str, event_type: str):
        """Check for suspicious activity patterns"""
        
        # Count recent events from this IP
        recent_events = await self.get_recent_events_by_ip(ip_address, minutes=30)
        
        suspicious_patterns = {
            'failed_login': 10,  # 10 failed logins in 30 minutes
            'rate_limit_exceeded': 5,  # 5 rate limit hits in 30 minutes
            'suspicious_access': 3  # 3 suspicious access attempts in 30 minutes
        }
        
        threshold = suspicious_patterns.get(event_type, 5)
        
        if len(recent_events) >= threshold:
            # Block IP temporarily
            await self.block_ip_temporarily(ip_address, duration_minutes=60)
            
            # Send alert to security team
            await self.send_security_alert({
                'type': 'suspicious_activity',
                'ip_address': ip_address,
                'event_type': event_type,
                'event_count': len(recent_events),
                'events': recent_events
            })
            
    async def block_ip_temporarily(self, ip_address: str, duration_minutes: int):
        """Temporarily block an IP address"""
        await self.redis_client.setex(
            f"blocked_ip:{ip_address}",
            duration_minutes * 60,
            json.dumps({
                'blocked_at': datetime.now().isoformat(),
                'duration_minutes': duration_minutes,
                'reason': 'suspicious_activity'
            })
        )
        
    async def is_ip_blocked(self, ip_address: str) -> bool:
        """Check if an IP address is blocked"""
        blocked_data = await self.redis_client.get(f"blocked_ip:{ip_address}")
        return blocked_data is not None

# Security middleware for IP blocking
class IPBlockingMiddleware(BaseHTTPMiddleware):
    """Middleware to block suspicious IP addresses"""
    
    def __init__(self, app):
        super().__init__(app)
        self.security_monitor = SecurityMonitor()
        
    async def dispatch(self, request: Request, call_next):
        client_ip = get_remote_address(request)
        
        # Check if IP is blocked
        if await self.security_monitor.is_ip_blocked(client_ip):
            return JSONResponse(
                status_code=403,
                content={
                    "success": False,
                    "message": "Access temporarily blocked due to suspicious activity",
                    "error_code": "IP_BLOCKED"
                }
            )
        
        response = await call_next(request)
        return response
```

**Tasks**:
1. Implement services/auth_service.py with advanced authentication features
2. Create middleware/security.py with rate limiting and security headers
3. Build services/cache_service.py with comprehensive caching strategies
4. Develop database/optimization.py with performance improvements
5. Implement services/background_tasks.py with Celery task management
6. Create config/security.py with security monitoring and IP blocking
7. Add comprehensive logging and monitoring throughout the application
8. Implement API key management for external service integrations
9. Add data encryption for sensitive information storage
10. Create security audit endpoints and reporting dashboard

Focus on production-ready security, scalability, and performance optimization.

---

## Prompt 9: Testing, Documentation, and Deployment

Building on Prompt 8, implement comprehensive testing suite, API documentation, and production deployment configuration with monitoring and CI/CD pipeline.

**Context**: You have a secure, optimized backend. Now create comprehensive tests, detailed API documentation, and production-ready deployment configuration.

**Tasks**:
1. Implement comprehensive test suite (unit, integration, performance tests)
2. Generate complete API documentation with examples
3. Create Docker deployment configuration
4. Set up CI/CD pipeline with GitHub Actions
5. Implement monitoring and logging infrastructure
6. Create deployment scripts and database migration management
7. Add health checks and system monitoring
8. Implement backup and disaster recovery procedures
9. Create admin dashboard and system management tools
10. Finalize production configuration and security hardening

This completes the comprehensive backend development guide for ZODIRA. Each prompt builds systematically on the previous ones, ensuring a complete, production-ready astrology and marriage matching platform.