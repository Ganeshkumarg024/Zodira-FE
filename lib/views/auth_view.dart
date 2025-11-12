import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../models/person_profile.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key});

  @override
  _AuthViewState createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isLoading = false;
  bool _isPhoneInput = true; // Track if user is entering phone or email

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Safe reference to ScaffoldMessenger
  ScaffoldMessengerState? _scaffoldMessenger;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Store safe reference to ScaffoldMessenger
    _scaffoldMessenger = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _identifierController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor:
          const Color(0xFFFFF8E1), // Use consistent background color
      body: Container(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),

                  // Logo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFCD34D), // primary
                          Color(0xFFF59E0B), // accent
                        ],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.star,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Title
                  const Text(
                    'Welcome to Zodira',
                    style: TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    authProvider.isOtpSent
                        ? 'Enter the verification code'
                        : 'Enter your phone number or email to continue',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Form
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (!authProvider.isOtpSent) ...[
                          // Identifier Input (Phone or Email)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                              border: Border.all(
                                color: const Color(0xFFFCD34D).withOpacity(0.2),
                              ),
                            ),
                            child: TextFormField(
                              controller: _identifierController,
                              keyboardType: _isPhoneInput
                                  ? TextInputType.phone
                                  : TextInputType.emailAddress,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: _isPhoneInput
                                    ? '+91 98765 43210'
                                    : 'user@astrology.com',
                                hintStyle: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 16,
                                ),
                                prefixIcon: Container(
                                  width: 60,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Icon(
                                    _isPhoneInput
                                        ? Icons.phone_android
                                        : Icons.email,
                                    color: const Color(0xFFFCD34D),
                                    size: 20,
                                  ),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 20,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your ${_isPhoneInput ? 'phone number' : 'email'}';
                                }
                                if (_isPhoneInput && value.length < 10) {
                                  return 'Please enter a valid phone number';
                                }
                                if (!_isPhoneInput &&
                                    !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                        .hasMatch(value)) {
                                  return 'Please enter a valid email address';
                                }
                                return null;
                              },
                              onChanged: (value) {
                                // Auto-detect input type based on content
                                setState(() {
                                  _isPhoneInput = !RegExp(r'@').hasMatch(value);
                                });
                              },
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Input type toggle (separate from input field)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Use ',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  if (mounted)
                                    setState(() {
                                      _isPhoneInput = !_isPhoneInput;
                                      _identifierController.clear();
                                      // Force keyboard type change by unfocusing and refocusing
                                      FocusScope.of(context).unfocus();
                                      Future.delayed(
                                          const Duration(milliseconds: 100),
                                          () {
                                        FocusScope.of(context)
                                            .requestFocus(FocusNode());
                                      });
                                    });
                                },
                                child: Text(
                                  _isPhoneInput
                                      ? 'email instead'
                                      : 'phone instead',
                                  style: const TextStyle(
                                    color: Color(0xFFFCD34D),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          // OTP Input
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                              border: Border.all(
                                color: const Color(0xFFFCD34D).withOpacity(0.2),
                              ),
                            ),
                            child: TextFormField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              maxLength: 6,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 8,
                              ),
                              decoration: InputDecoration(
                                hintText: '000000',
                                hintStyle: TextStyle(
                                  color: Colors.grey.shade300,
                                  fontSize: 24,
                                  letterSpacing: 8,
                                ),
                                prefixIcon: Container(
                                  width: 60,
                                  child: Icon(
                                    Icons.lock_outline,
                                    color: const Color(0xFFFCD34D),
                                    size: 24,
                                  ),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 20,
                                ),
                                counterText: '',
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter the OTP';
                                }
                                if (value.length != 6) {
                                  return 'Please enter a valid 6-digit OTP';
                                }
                                return null;
                              },
                            ),
                          ),

                          const SizedBox(height: 16),

                          const SizedBox(height: 16),

                          // Resend OTP
                          TextButton(
                            onPressed: _isLoading
                                ? null
                                : () async {
                                    if (mounted)
                                      setState(() => _isLoading = true);
                                    final success =
                                        await authProvider.initiateAuth(
                                            _identifierController.text);
                                    if (mounted) {
                                      if (success) {
                                        _scaffoldMessenger!.showSnackBar(
                                          const SnackBar(
                                            content:
                                                Text('OTP sent successfully'),
                                            backgroundColor: Color(0xFF10B981),
                                          ),
                                        );
                                      }
                                      setState(() => _isLoading = false);
                                    }
                                  },
                            child: Text(
                              'Didn\'t receive OTP? Resend',
                              style: TextStyle(
                                color: const Color(0xFFFCD34D),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 32),

                        // Primary Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: (_isLoading ||
                                    authProvider.isAuthenticating)
                                ? null
                                : () async {
                                    if (_formKey.currentState!.validate()) {
                                      setState(() => _isLoading = true);

                                      try {
                                        if (!authProvider.isOtpSent) {
                                          final success =
                                              await authProvider.initiateAuth(
                                                  _identifierController.text);
                                          if (success) {
                                            _scaffoldMessenger!.showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'OTP sent successfully'),
                                                backgroundColor:
                                                    Color(0xFF10B981),
                                              ),
                                            );
                                          } else {
                                            _scaffoldMessenger!.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                    authProvider.errorMessage ??
                                                        'Failed to send OTP'),
                                                backgroundColor:
                                                    Color(0xFFDC2626),
                                              ),
                                            );
                                          }
                                        } else {
                                          final success = await authProvider
                                              .verifyOtp(_otpController.text);

                                          if (!success) {
                                            _scaffoldMessenger!.showSnackBar(
                                              SnackBar(
                                                content: Text(authProvider
                                                        .errorMessage ??
                                                    'OTP verification failed'),
                                                backgroundColor:
                                                    Color(0xFFDC2626),
                                              ),
                                            );
                                          }
                                          // Navigation will be handled by AuthWrapper
                                        }
                                      } finally {
                                        if (mounted)
                                          setState(() => _isLoading = false);
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              backgroundColor: const Color(0xFFFCD34D),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 8,
                              shadowColor:
                                  const Color(0xFFFCD34D).withOpacity(0.3),
                              disabledBackgroundColor: Colors.grey.shade300,
                            ),
                            child: _isLoading || authProvider.isAuthenticating
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : Text(
                                    authProvider.isOtpSent
                                        ? (authProvider.isNewUser
                                            ? 'Verify & Create Profile'
                                            : 'Verify & Continue')
                                        : 'Send OTP',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Divider
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 1,
                                color: Colors.grey.shade300,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'or',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 1,
                                color: Colors.grey.shade300,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Google Sign In
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () async {
                              if (authProvider.isAuthenticating || _isLoading)
                                return;

                              if (mounted) setState(() => _isLoading = true);
                              try {
                                final ok =
                                    await authProvider.signInWithGoogle();
                                if (!mounted) return;

                                if (ok) {
                                  final next = authProvider.nextStep;
                                  if (next == 'dashboard') {
                                    Navigator.pushReplacementNamed(
                                        context, '/dashboard');
                                  } else {
                                    Navigator.pushReplacementNamed(
                                        context, '/create_profile');
                                  }
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        authProvider.errorMessage ??
                                            'Google sign-in failed. Please try again.',
                                      ),
                                      backgroundColor: const Color(0xFFDC2626),
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Sign-in error: ${e.toString()}',
                                    ),
                                    backgroundColor: const Color(0xFFDC2626),
                                  ),
                                );
                              } finally {
                                if (mounted) setState(() => _isLoading = false);
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(
                                color: Color(0xFFFCD34D),
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              backgroundColor: Colors.white,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  'assets/images/google_logo.svg',
                                  width: 24,
                                  height: 24,
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Continue with Google',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Error Message
                        if (authProvider.errorMessage != null)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFFECACA),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Color(0xFFDC2626),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    authProvider.errorMessage!,
                                    style: const TextStyle(
                                      color: Color(0xFFDC2626),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Back to Phone Input (when in OTP mode)
                        if (authProvider.isOtpSent) ...[
                          const SizedBox(height: 24),
                          TextButton(
                            onPressed: () {
                              authProvider.resetAuthState();
                              if (mounted) {
                                setState(() {
                                  _otpController.clear();
                                });
                              }
                            },
                            child: const Text(
                              'Change Identifier',
                              style: TextStyle(
                                color: Color(0xFFFCD34D),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
