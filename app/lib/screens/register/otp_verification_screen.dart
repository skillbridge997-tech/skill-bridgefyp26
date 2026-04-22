import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:student_tutor_app/utils/constants.dart';

class OtpVerificationScreen extends StatefulWidget {
  static const routeName = '/verify-otp';

  final String email;
  final Map<String, dynamic> registrationData;

  const OtpVerificationScreen({
    super.key,
    required this.email,
    required this.registrationData,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();

  bool _isLoading = false;
  bool _canResend = false;
  bool _isExpired = false;
  int _resendCountdown = 60;
  int _expiryCountdown = 600; // 10 minutes
  Timer? _resendTimer;
  Timer? _expiryTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    _startExpiryTimer();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _focusNode.dispose();
    _resendTimer?.cancel();
    _expiryTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendCountdown = 60;
    _canResend = false;
    _resendTimer?.cancel();

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel();
      }
    });
  }

  void _startExpiryTimer() {
    _expiryCountdown = 600;
    _isExpired = false;
    _expiryTimer?.cancel();

    _expiryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_expiryCountdown > 0) {
        setState(() {
          _expiryCountdown--;
        });
      } else {
        setState(() {
          _isExpired = true;
        });
        timer.cancel();
      }
    });
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  Future<void> _verifyOtp() async {
    // Server-side email OTP verification has been removed. Users must verify via Firebase phone OTP.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Email OTP verification is disabled. Please verify using phone SMS.'),
        backgroundColor: kErrorColor,
      ),
    );
  }

  Future<void> _resendOtp() async {
    // Resend not supported because server-side email OTP is removed. Ask user to use phone verification.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resend disabled. Use phone verification instead.'), backgroundColor: kErrorColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 22,
        color: kTextColor,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: kPrimaryColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        color: Colors.white,
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        border: Border.all(color: kPrimaryColor, width: 2),
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        border: Border.all(color: kSecondaryColor),
        color: kSecondaryColor.withOpacity(0.1),
      ),
    );

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text('Verify Email'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Warning dialog before going back
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Cancel Verification?'),
                content: const Text(
                  'Going back will cancel the registration process. You will need to register again.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Stay'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Go Back', style: TextStyle(color: kErrorColor)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kDefaultPadding * 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Step indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStepIndicator(1, 'Create Account', true),
                  Container(
                    width: 40,
                    height: 2,
                    color: kPrimaryColor,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  _buildStepIndicator(2, 'Verify Email', false),
                ],
              ),
              const SizedBox(height: kDefaultPadding * 3),

              // Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: kPrimaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.email_outlined,
                  size: 64,
                  color: kPrimaryColor,
                ),
              ),
              const SizedBox(height: kDefaultPadding * 2),

              // Title
              Text(
                'Verify Your Email',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: kDefaultPadding),

              // Description
              Text(
                'We sent a 6-digit verification code to',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kTextLightColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                widget.email,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: kPrimaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: kDefaultPadding * 3),

              // Note: Server-side email OTP verification has been deprecated.
              const SizedBox(height: kDefaultPadding),
              Text(
                'Email-based OTP verification is disabled. Please verify your phone number using the SMS verification flow during registration.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: kTextLightColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: kDefaultPadding * 2),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back to Registration'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int step, String label, bool completed) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: completed ? kSecondaryColor : kPrimaryColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: completed
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : Text(
                    step.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: kTextLightColor,
          ),
        ),
      ],
    );
  }
}

