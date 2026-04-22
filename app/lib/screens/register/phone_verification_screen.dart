import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:student_tutor_app/services/firebase_phone_auth_service.dart';
import 'package:student_tutor_app/utils/constants.dart';

class PhoneVerificationScreen extends StatefulWidget {
  // ADD THIS LINE
  static const routeName = '/phone-verification';

  final String verificationId;
  final String phone; // normalized E.164
  const PhoneVerificationScreen({super.key, required this.verificationId, required this.phone});

  @override
  State<PhoneVerificationScreen> createState() => _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();

  bool _isLoading = false;
  bool _canResend = false;
  bool _isExpired = false;
  int _resendCountdown = 60;
  int _expiryCountdown = 600; // 10 minutes
  Timer? _resendTimer;
  Timer? _expiryTimer;
  String _verificationId = '';

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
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

  Future<void> _verifyCode() async {
    if (_pinController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the 6-digit code'), backgroundColor: kErrorColor),
      );
      return;
    }

    if (_isExpired) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Code expired, please resend.'), backgroundColor: kErrorColor),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebasePhoneAuthService.instance.verifyCode(
        _verificationId,
        _pinController.text.trim(),
      );

      // SUCCESS
      Navigator.of(context).pop({'success': true});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification failed: $e'), backgroundColor: kErrorColor),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }


  Future<void> _resendCode() async {
    if (!_canResend) return;
    setState(() { _isLoading = true; });
    try {
      final newVerId = await FirebasePhoneAuthService.instance.sendCode(widget.phone);
      _verificationId = newVerId;
      _startResendTimer();
      _startExpiryTimer();
      _pinController.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Verification code resent'), backgroundColor: kSecondaryColor));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Resend failed: ${e.toString()}'), backgroundColor: kErrorColor));
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(fontSize: 22, color: kTextColor, fontWeight: FontWeight.w600),
      decoration: BoxDecoration(border: Border.all(color: kPrimaryColor.withOpacity(0.3)), borderRadius: BorderRadius.circular(8), color: Colors.white),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Phone'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(kDefaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              Text('Enter the 6-digit code sent to', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: kTextLightColor)),
              const SizedBox(height: 6),
              Text(widget.phone, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: kPrimaryColor)),
              const SizedBox(height: 18),
              Pinput(
                controller: _pinController,
                focusNode: _focusNode,
                length: 6,
                defaultPinTheme: defaultPinTheme,
                showCursor: true,
                onCompleted: (pin) => _verifyCode(),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              if (!_isExpired)
                Text('Expires in ${_formatTime(_expiryCountdown)}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: kTextLightColor)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _verifyCode,
                child: _isLoading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Verify'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _canResend && !_isLoading ? _resendCode : null,
                child: _canResend ? const Text('Resend Code') : Text('Resend in ${_formatTime(_resendCountdown)}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
