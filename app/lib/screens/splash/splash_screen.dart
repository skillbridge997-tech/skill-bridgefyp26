import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/screens/dashboard/dashboard_screen.dart';
import 'package:student_tutor_app/screens/login/login_screen.dart';
import 'package:student_tutor_app/utils/constants.dart';

class SplashScreen extends StatefulWidget {
  static const routeName = '/splash';
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to ensure the build method has completed
    // and the AuthProvider is available.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthAndNavigate();
    });
  }

  Future<void> _checkAuthAndNavigate() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // This listener will navigate when the auth status changes
    // from uninitialized.
    void authListener() {
      if (authProvider.status == AuthStatus.authenticated) {
        Navigator.of(context).pushReplacementNamed(DashboardScreen.routeName);
      } else if (authProvider.status == AuthStatus.unauthenticated) {
        Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
      }
      // If still authenticating, the listener will be called again
      // when the status changes.
    }

    authProvider.addListener(authListener);

    // If status is already decided, navigate immediately
    if (authProvider.status != AuthStatus.uninitialized &&
        authProvider.status != AuthStatus.authenticating) {
      authListener(); // Call listener manually
      authProvider.removeListener(authListener); // Clean up
    }
    // If it's uninitialized, the provider's constructor
    // already called tryAutoLogin(), and the listener will handle it.
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FlutterLogo(size: 100), // Replace with your app logo
            SizedBox(height: 20),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(kPrimaryColor),
            ),
          ],
        ),
      ),
    );
  }
}