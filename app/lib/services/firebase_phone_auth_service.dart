import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';

class FirebasePhoneAuthService {
  FirebasePhoneAuthService._();
  static final FirebasePhoneAuthService instance = FirebasePhoneAuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Sends OTP and returns:
  /// - 'AUTO_VERIFIED' if instant verification happened
  /// - verificationId if manual OTP is required
  Future<String> sendCode(String phone) async {
    final completer = Completer<String>();

    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: const Duration(seconds: 60),

      verificationCompleted: (PhoneAuthCredential credential) async {
        // Auto verified → sign in & sign out immediately
        try {
          await _auth.signInWithCredential(credential);
          await _auth.signOut();
          if (!completer.isCompleted) {
            completer.complete('AUTO_VERIFIED');
          }
        } catch (e) {
          if (!completer.isCompleted) {
            completer.completeError(
              Exception('Auto verification failed'),
            );
          }
        }
      },

      verificationFailed: (FirebaseAuthException e) {
        if (!completer.isCompleted) {
          completer.completeError(
            Exception(e.message ?? 'Phone verification failed'),
          );
        }
      },

      codeSent: (String verificationId, int? resendToken) {
        if (!completer.isCompleted) {
          completer.complete(verificationId);
        }
      },

      codeAutoRetrievalTimeout: (String verificationId) {
        if (!completer.isCompleted) {
          completer.complete(verificationId);
        }
      },
    );

    return completer.future;
  }

  /// Verifies OTP by signing in and immediately signing out
  Future<void> verifyCode(String verificationId, String smsCode) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      await _auth.signInWithCredential(credential);
      await _auth.signOut(); // ⛔ Important
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Invalid verification code');
    }
  }
}
