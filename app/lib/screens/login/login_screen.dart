import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/screens/dashboard/dashboard_screen.dart';
import 'package:student_tutor_app/screens/register/registration_screen.dart';
import 'package:student_tutor_app/utils/constants.dart';
import 'package:student_tutor_app/utils/validation_mixin.dart';
import 'package:student_tutor_app/widgets/custom_button.dart';
import 'package:student_tutor_app/widgets/custom_text_field.dart';
import 'package:student_tutor_app/widgets/password_field.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with ValidationMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return; // Invalid form
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (success && mounted) {
      Navigator.of(context).pushReplacementNamed(DashboardScreen.routeName);
    } else if (mounted) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Login failed. Please try again.'),
          backgroundColor: kErrorColor,
        ),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(kDefaultPadding * 2),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome Back!',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Login to continue your learning journey.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: kDefaultPadding * 2.5),

                  // Email or Phone Field
                  CustomTextField(
                    controller: _emailController,
                    labelText: 'Email or Phone',
                    hintText: 'you@example.com or 03xxxxxxxxx',
                    prefixIcon: Icons.person_outline,
                    keyboardType: TextInputType.text,
                    validator: validateEmailOrPhone,
                  ),
                  const SizedBox(height: kDefaultPadding),

                  // Password Field
                  PasswordField(
                    controller: _passwordController,
                    validator: validatePassword,
                    labelText: 'Password',
                  ),
                  const SizedBox(height: kDefaultPadding * 2),

                  // Login Button
                  CustomButton(
                    text: 'Login',
                    onPressed: _submit,
                    isLoading: authProvider.status == AuthStatus.authenticating,
                  ),
                  const SizedBox(height: kDefaultPadding * 1.5),

                  // Register Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushNamed(RegistrationScreen.routeName);
                        },
                        child: Text(
                          'Register Now',
                          style: TextStyle(
                            color: kPrimaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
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