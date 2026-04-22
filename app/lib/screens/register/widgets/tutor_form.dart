import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/screens/register/email_otp_screen.dart';
import 'package:student_tutor_app/utils/constants.dart';
import 'package:student_tutor_app/utils/validation_mixin.dart';
import 'package:student_tutor_app/widgets/custom_button.dart';
import 'package:student_tutor_app/widgets/custom_text_field.dart';
import 'package:student_tutor_app/widgets/multi_select_chip.dart';
import 'package:student_tutor_app/widgets/password_field.dart';

class TutorForm extends StatefulWidget {
  const TutorForm({super.key});

  @override
  State<TutorForm> createState() => _TutorFormState();
}

class _TutorFormState extends State<TutorForm> with ValidationMixin {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _hourlyFeeController = TextEditingController();
  final _creditHoursController = TextEditingController();
  final _experienceController = TextEditingController();
  final _bioController = TextEditingController();

  // Form values
  String? _qualification;
  String? _board;
  List<String> _selectedClasses = [];
  List<String> _selectedSubjects = [];
  String? _mode;

  final List<String> _qualificationOptions = [
    'Matric',
    'Intermediate',
    'Graduate',
    'Masters',
    'PhD',
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _hourlyFeeController.dispose();
    _creditHoursController.dispose();
    _experienceController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the errors in the form.'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    // Check all selection fields
    if (_qualification == null ||
        _board == null ||
        _selectedClasses.isEmpty ||
        _selectedSubjects.isEmpty ||
        _mode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all options (Qualification, Board, Classes, Subjects, Mode).'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Helper function to map board to API format
    String mapBoard(String? board) {
      if (board == 'Karachi Board') return 'karachi_board';
      if (board == 'Cambridge') return 'cambridge';
      return 'cambridge'; // default
    }

    // Helper function to map mode to API format
    String mapMode(String? mode) {
      if (mode == 'Online') return 'online';
      if (mode == 'Offline') return 'offline';
      if (mode == 'Both') return 'both';
      return 'online'; // default
    }

    // Package data to match API format
    final Map<String, dynamic> data = {
      'fullName': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'password': _passwordController.text.trim(),
      'category': 'teacher',
      'board': mapBoard(_board),
      'classes': _selectedClasses,
      'subjects': _selectedSubjects,
      'mode': mapMode(_mode),
      'address': _addressController.text.trim(),
      'cityArea': _cityController.text.trim(),
      'qualification': _qualification,
      'image': '',
      'creditHours': 0,
      'parentOf': null,
      'children': [],
    };

    // Add phone number (no Firebase verification needed)
    final rawPhone = _phoneController.text.trim();
    if (rawPhone.isNotEmpty) {
      data['phone'] = rawPhone;
    }

    // Optional fields
    if (_hourlyFeeController.text.trim().isNotEmpty) {
      data['hourlyFee'] = int.tryParse(_hourlyFeeController.text.trim()) ?? 0;
    }
    if (_creditHoursController.text.trim().isNotEmpty) {
      data['creditHours'] = int.tryParse(_creditHoursController.text.trim()) ?? 0;
    }

    // Experience years
    if (_experienceController.text.trim().isNotEmpty) {
      data['experienceYears'] = int.tryParse(_experienceController.text.trim()) ?? 0;
    } else {
      data['experienceYears'] = 0;
    }

    // Bio maps to 'about' field
    data['about'] = _bioController.text.trim();

    // Log payload
    print('📤 Sending registration payload (tutor): $data');

    final success = await authProvider.registerTutor(data);

    if (success && mounted) {
      // Registration successful - OTP sent to email
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP sent to your email. Please verify to complete registration.'),
          backgroundColor: kSecondaryColor,
          duration: Duration(seconds: 3),
        ),
      );

      // Navigate to Email OTP Screen
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => EmailOtpScreen(
            email: _emailController.text.trim(),
          ),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Registration failed.'),
          backgroundColor: kErrorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tutor Registration', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: kDefaultPadding * 1.5),

          // --- Basic Info ---
          CustomTextField(
            controller: _emailController,
            labelText: 'Email',
            keyboardType: TextInputType.emailAddress,
            validator: validateEmail,
          ),
          const SizedBox(height: kDefaultPadding),
          PasswordField(controller: _passwordController, validator: validatePassword),
          const SizedBox(height: kDefaultPadding),
          CustomTextField(
            controller: _nameController,
            labelText: 'Full Name',
            validator: validateFullName,
          ),
          const SizedBox(height: kDefaultPadding),
          CustomTextField(
            controller: _phoneController,
            labelText: 'Phone Number (03xxxxxxxxx)',
            keyboardType: TextInputType.phone,
            validator: validatePhone,
          ),
          const SizedBox(height: kDefaultPadding),
          CustomTextField(
            controller: _addressController,
            labelText: 'Address',
            validator: validateAddress,
          ),
          const SizedBox(height: kDefaultPadding),
          CustomTextField(
            controller: _cityController,
            labelText: 'City / Area',
            validator: (v) => validateSimpleText(v, 'City'),
          ),
          const SizedBox(height: kDefaultPadding * 1.5),

          // --- Professional Info ---
          _buildSectionTitle(context, 'Professional Details'),

          // Qualification Dropdown
          DropdownButtonFormField<String>(
            value: _qualification,
            hint: const Text('Qualification'),
            decoration: const InputDecoration(),
            items: _qualificationOptions.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (newValue) {
              setState(() => _qualification = newValue);
            },
            validator: (value) => value == null ? 'Qualification is required.' : null,
          ),
          const SizedBox(height: kDefaultPadding),

          // Board Radio Group (O-Level and A-Level removed)
          _buildRadioGroup(
            title: 'Board',
            options: ['Karachi Board', 'Cambridge'],
            groupValue: _board,
            onChanged: (value) => setState(() => _board = value),
          ),
          const SizedBox(height: kDefaultPadding),

          // Class Multi-Select
          MultiSelectChipField(
            items: const ['9', '10', '11', '12'],
            title: 'Classes You Can Teach',
            initialValue: _selectedClasses,
            onConfirm: (values) {
              setState(() => _selectedClasses = values);
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select at least one class.';
              }
              return null;
            },
          ),
          const SizedBox(height: kDefaultPadding),

          // Subjects Multi-Select
          MultiSelectChipField(
            items: kSubjectList,
            title: 'Subjects You Can Teach',
            initialValue: _selectedSubjects,
            onConfirm: (values) {
              setState(() => _selectedSubjects = values);
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select at least one subject.';
              }
              return null;
            },
          ),
          const SizedBox(height: kDefaultPadding),

          // Mode Radio Group
          _buildRadioGroup(
            title: 'Mode',
            options: ['Online', 'Offline', 'Both'],
            groupValue: _mode,
            onChanged: (value) => setState(() => _mode = value),
          ),
          const SizedBox(height: kDefaultPadding * 1.5),

          // --- Optional Info ---
          _buildSectionTitle(context, 'Additional Details (Optional)'),

          // Hourly Fee
          CustomTextField(
            controller: _hourlyFeeController,
            labelText: 'Hourly Fee (Rs.)',
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value != null && value.isNotEmpty) {
                final fee = int.tryParse(value);
                if (fee == null || fee <= 0) {
                  return 'Please enter a valid fee';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: kDefaultPadding),

          // Credit Hours
          CustomTextField(
            controller: _creditHoursController,
            labelText: 'Credit Hours per Week',
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value != null && value.isNotEmpty) {
                final hours = int.tryParse(value);
                if (hours == null || hours <= 0) {
                  return 'Please enter valid hours';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: kDefaultPadding),

          // Experience
          CustomTextField(
            controller: _experienceController,
            labelText: 'Teaching Experience (Years)',
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value != null && value.isNotEmpty) {
                final years = int.tryParse(value);
                if (years == null || years < 0) {
                  return 'Please enter valid years';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: kDefaultPadding),

          // Bio
          CustomTextField(
            controller: _bioController,
            labelText: 'Bio / About Yourself',
            maxLines: 3,
          ),
          const SizedBox(height: kDefaultPadding * 2),

          // --- Submit Button ---
          CustomButton(
            text: 'Register as Tutor',
            onPressed: _submit,
            isLoading: authProvider.status == AuthStatus.authenticating,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildRadioGroup({
    required String title,
    required List<String> options,
    required String? groupValue,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(kDefaultPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: kTextColor,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            children: options.map((option) {
              return ChoiceChip(
                label: Text(option),
                selected: groupValue == option,
                onSelected: (selected) {
                  if (selected) {
                    onChanged(option);
                  }
                },
                selectedColor: kPrimaryColor.withOpacity(0.1),
                labelStyle: TextStyle(
                  color: groupValue == option ? kPrimaryColor : kTextLightColor,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: kBackgroundColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: groupValue == option ? kPrimaryColor : Colors.grey.shade300,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}