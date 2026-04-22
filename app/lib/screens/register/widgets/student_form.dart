import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/screens/register/email_otp_screen.dart';
import 'package:student_tutor_app/utils/constants.dart';
import 'package:student_tutor_app/utils/validation_mixin.dart';
import 'package:student_tutor_app/widgets/custom_button.dart';
import 'package:student_tutor_app/widgets/custom_text_field.dart';
import 'package:student_tutor_app/widgets/multi_select_chip.dart';
import 'package:student_tutor_app/widgets/password_field.dart';

class StudentForm extends StatefulWidget {
  const StudentForm({super.key});

  @override
  State<StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends State<StudentForm> with ValidationMixin {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _emailController = TextEditingController();
  final _parentEmailController = TextEditingController();
  final _parentNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();

  // Form values
  String? _board;
  String? _class;
  List<String> _selectedSubjects = [];
  String? _mode;
  Position? _currentPosition;
  String _locationMessage = 'Get Current Location';

  @override
  void dispose() {
    _emailController.dispose();
    _parentEmailController.dispose();
    _parentNameController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    setState(() {
      _locationMessage = 'Fetching location...';
    });

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() { _locationMessage = 'Location services are disabled.'; });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location services are disabled.')));
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() { _locationMessage = 'Location permissions are denied.'; });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permissions are denied.')));
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() { _locationMessage = 'Location permissions are permanently denied.'; });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permissions are permanently denied.')));
      return;
    }

    try {
      _currentPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high
      );
      setState(() {
        _locationMessage = 'Location Fetched Successfully!';
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location Fetched!'), backgroundColor: kSecondaryColor,));
    } catch(e) {
      setState(() { _locationMessage = 'Error fetching location.'; });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fix the errors in the form.'), backgroundColor: kErrorColor)
      );
      return;
    }

    // Check all selection fields
    if (_board == null || _class == null || _mode == null || _selectedSubjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all options (Board, Class, Mode, Subjects).'), backgroundColor: kErrorColor)
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Helper function to map board to API format
    String mapBoard(String? board) {
      if (board == 'Karachi Board') return 'karachi_board';
      if (board == 'Cambridge') return 'cambridge';
      return 'karachi_board'; // default
    }

    // Helper function to map class to API format
    String mapClass(String? cls) {
      return cls ?? '9'; // Send as is: '9', '10', '11', '12'
    }

    // Helper function to map subjects to API format
    List<String> mapSubjects(List<String> subjects) {
      return subjects; // Send as is from the list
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
      'category': 'student',
      'board': mapBoard(_board),
      'classes': [mapClass(_class)],
      'subjects': mapSubjects(_selectedSubjects),
      'mode': mapMode(_mode),
      'address': _addressController.text.trim(),
      'cityArea': _cityController.text.trim(),
      'image': '',
      'parentOf': null,
      'children': [],
    };

    // Add optional parent email if provided
    if (_parentEmailController.text.trim().isNotEmpty) {
      data['parentEmail'] = _parentEmailController.text.trim();
    }

    // Add optional parent name if provided
    if (_parentNameController.text.trim().isNotEmpty) {
      data['parentName'] = _parentNameController.text.trim();
    }

    // Add location if available
    if (_currentPosition != null) {
      data['location'] = {
        'latitude': _currentPosition!.latitude,
        'longitude': _currentPosition!.longitude
      };
    }

    // Add phone number (no Firebase verification needed)
    final rawPhone = _phoneController.text.trim();
    if (rawPhone.isNotEmpty) {
      data['phone'] = rawPhone;
    }

    // Log payload immediately before triggering the registration API
    print('📤 Sending registration payload (student): $data');

    final success = await authProvider.registerStudent(data);

    if (success && mounted) {
      // Registration successful - OTP sent to email
      // Navigate to email OTP verification screen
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
          Text('Student Registration', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: kDefaultPadding * 1.5),

          // --- Basic Info ---
          CustomTextField(controller: _emailController, labelText: 'Email', keyboardType: TextInputType.emailAddress, validator: validateEmail),
          const SizedBox(height: kDefaultPadding),
          CustomTextField(controller: _parentEmailController, labelText: 'Parent Email', keyboardType: TextInputType.emailAddress, validator: validateEmail),
          const SizedBox(height: kDefaultPadding),
          CustomTextField(controller: _parentNameController, labelText: 'Parent Name', validator: (v) => validateSimpleText(v, 'Parent Name')),
          const SizedBox(height: kDefaultPadding),
          PasswordField(controller: _passwordController, validator: validatePassword),
          const SizedBox(height: kDefaultPadding),
          CustomTextField(controller: _nameController, labelText: 'Full Name', validator: validateFullName),
          const SizedBox(height: kDefaultPadding),
          CustomTextField(controller: _phoneController, labelText: 'Phone Number (03xxxxxxxxx)', keyboardType: TextInputType.phone, validator: validatePhone),
          const SizedBox(height: kDefaultPadding * 1.5),

          // --- Academic Info ---
          _buildSectionTitle(context, 'Academic Details'),
          _buildRadioGroup(
            title: 'Board',
            options: ['Karachi Board', 'Cambridge'],
            groupValue: _board,
            onChanged: (value) => setState(() => _board = value),
          ),
          const SizedBox(height: kDefaultPadding),
          _buildRadioGroup(
            title: 'Class',
            options: ['9', '10', '11', '12'],
            groupValue: _class,
            onChanged: (value) => setState(() => _class = value),
          ),
          const SizedBox(height: kDefaultPadding),
          MultiSelectChipField(
            items: kSubjectList,
            title: 'Subjects',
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
          const SizedBox(height: kDefaultPadding * 1.5),

          // --- Location & Mode ---
          _buildSectionTitle(context, 'Location & Mode'),
          _buildRadioGroup(
            title: 'Mode',
            options: ['Online', 'Offline', 'Both'],
            groupValue: _mode,
            onChanged: (value) => setState(() => _mode = value),
          ),
          const SizedBox(height: kDefaultPadding),
          CustomTextField(controller: _addressController, labelText: 'Address', validator: validateAddress),
          const SizedBox(height: kDefaultPadding),
          CustomTextField(controller: _cityController, labelText: 'City / Area', validator: (v) => validateSimpleText(v, 'City')),
          const SizedBox(height: kDefaultPadding),
          OutlinedButton.icon(
            icon: _currentPosition != null ? const Icon(Icons.check_circle, color: kSecondaryColor) : const Icon(Icons.location_on_outlined),
            label: Text(_locationMessage),
            onPressed: _getCurrentLocation,
            style: OutlinedButton.styleFrom(
              foregroundColor: kTextColor,
              side: const BorderSide(color: kTextLightColor),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kDefaultBorderRadius)),
            ),
          ),
          const SizedBox(height: kDefaultPadding * 2),

          // --- Submit Button ---
          CustomButton(
            text: 'Register as Student',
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
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kTextColor)),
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
                selectedColor: kPrimaryColor.withValues(alpha: 0.1),
                labelStyle: TextStyle(
                  color: groupValue == option ? kPrimaryColor : kTextLightColor,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: kBackgroundColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                        color: groupValue == option ? kPrimaryColor : Colors.grey.shade300
                    )
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

