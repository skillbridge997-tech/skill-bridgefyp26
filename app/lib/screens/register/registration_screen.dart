import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/providers/registration_provider.dart';
import 'package:student_tutor_app/screens/register/widgets/student_form.dart';
import 'package:student_tutor_app/screens/register/widgets/tutor_form.dart';
import 'package:student_tutor_app/utils/constants.dart';

class RegistrationScreen extends StatelessWidget {
  static const routeName = '/register';
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'I am a...',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // User Type Radio Buttons
            Consumer<RegistrationProvider>(
              builder: (context, provider, child) {
                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                  ),
                  child: Row(
                    children: [
                      _buildUserTypeOption(context, provider, 'student', Icons.school_outlined),
                      _buildUserTypeOption(context, provider, 'tutor', Icons.work_outline),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: kDefaultPadding * 1.5),

            // AnimatedSwitcher to show the correct form
            Consumer<RegistrationProvider>(
              builder: (context, provider, child) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: provider.userType == 'student'
                      ? StudentForm(key: const ValueKey('student_form'))
                      : TutorForm(key: const ValueKey('tutor_form')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserTypeOption(
      BuildContext context, RegistrationProvider provider, String type, IconData icon) {
    final bool isSelected = provider.userType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => provider.setUserType(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? kPrimaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(kDefaultBorderRadius - 4),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : kPrimaryColor,
              ),
              const SizedBox(height: 8),
              Text(
                type.replaceFirst(type[0], type[0].toUpperCase()),
                style: TextStyle(
                  color: isSelected ? Colors.white : kPrimaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}