import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/models/course_model.dart';
import 'package:student_tutor_app/models/user_model.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/screens/course/add_course_screen.dart';
import 'package:student_tutor_app/screens/course/course_detail_screen.dart';
import 'package:student_tutor_app/screens/course/my_courses_screen.dart';
import 'package:student_tutor_app/screens/login/login_screen.dart';
import 'package:student_tutor_app/services/api_service.dart';
import 'package:student_tutor_app/services/authenticated_api_service.dart';
import 'package:student_tutor_app/services/course_service.dart';
import 'package:student_tutor_app/services/teacher_profile_service.dart';
import 'package:student_tutor_app/utils/constants.dart';
import 'package:student_tutor_app/widgets/multi_select_chip.dart';

class AccountTab extends StatefulWidget {
  const AccountTab({super.key});

  @override
  State<AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends State<AccountTab> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isEditing = false;

  // Course related
  final CourseService _courseService = CourseService();
  List<CourseModel> _courses = [];
  bool _isLoadingCourses = true;

  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  late TextEditingController _bioController;
  late TextEditingController _offlineFeeController;
  late TextEditingController _onlineFeeController;
  late TextEditingController _packageFeeController;

  // Selection fields
  String? _selectedBoard;
  List<String> _selectedSubjects = [];

  // Image handling
  File? _selectedImage;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.token;
    final user = authProvider.user;

    if (token == null || user?.role != 'teacher') {
      return;
    }

    try {
      final courses = await _courseService.getTeacherCourses(token);
      if (mounted) {
        setState(() {
          _courses = courses;
          _isLoadingCourses = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCourses = false;
        });
      }
    }
  }

  void _initializeControllers() {
    final user = Provider.of<AuthProvider>(context, listen: false).user;

    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _addressController = TextEditingController(text: user?.address ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    _offlineFeeController = TextEditingController(text: user?.hourlyRate ?? '');
    _onlineFeeController = TextEditingController(text: '');
    _packageFeeController = TextEditingController(text: '');

    _selectedBoard = user?.board;
    _selectedSubjects = user?.subjects ?? [];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    _offlineFeeController.dispose();
    _onlineFeeController.dispose();
    _packageFeeController.dispose();
    super.dispose();
  }

  void _toggleEditMode() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  Widget _buildProfileImage(UserModel user) {
    // If there's a selected image (just picked), show it
    if (_selectedImage != null) {
      return CircleAvatar(
        radius: 47,
        backgroundImage: FileImage(_selectedImage!),
      );
    }

    // If user has a profile picture URL
    if (user.profilePicUrl != null && user.profilePicUrl!.isNotEmpty) {
      // Check if it's a base64 string
      if (user.profilePicUrl!.startsWith('data:image')) {
        try {
          // Extract base64 string from data URL
          final base64String = user.profilePicUrl!.split(',')[1];
          final bytes = base64Decode(base64String);
          return CircleAvatar(
            radius: 47,
            backgroundImage: MemoryImage(bytes),
          );
        } catch (e) {
          print('❌ Error decoding base64 image: $e');
          // Fallback to initials
          return CircleAvatar(
            radius: 47,
            backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: kPrimaryColor,
              ),
            ),
          );
        }
      } else {
        // It's a regular URL
        return CircleAvatar(
          radius: 47,
          backgroundImage: NetworkImage(user.profilePicUrl!),
        );
      }
    }

    // No image, show initials
    return CircleAvatar(
      radius: 47,
      backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
      child: Text(
        user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
        style: const TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: kPrimaryColor,
        ),
      ),
    );
  }

  Future<String> _compressAndConvertToBase64(File imageFile) async {
    try {
      print('🗜️ Compressing image...');

      // Read image
      final bytes = await imageFile.readAsBytes();
      print('📏 Original size: ${bytes.length} bytes (${(bytes.length / 1024).toStringAsFixed(2)} KB)');

      final image = img.decodeImage(bytes);

      if (image == null) throw Exception('Failed to decode image');

      // Resize to max 800px width while maintaining aspect ratio
      final resized = img.copyResize(image, width: 800);
      print('📐 Resized to: ${resized.width}x${resized.height}');

      // Compress as JPEG with 85% quality
      final compressed = img.encodeJpg(resized, quality: 85);
      print('📦 Compressed size: ${compressed.length} bytes (${(compressed.length / 1024).toStringAsFixed(2)} KB)');
      print('✅ Compression ratio: ${((1 - compressed.length / bytes.length) * 100).toStringAsFixed(1)}% smaller');

      // Convert to base64
      final base64String = base64Encode(compressed);
      return 'data:image/jpeg;base64,$base64String';
    } catch (e) {
      print('❌ Compression error: $e');
      rethrow;
    }
  }

  Future<void> _pickAndUploadImage() async {
    try {
      // Show image source options
      final ImageSource? source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (BuildContext context) {
          return SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_camera),
                  title: const Text('Take Photo'),
                  onTap: () => Navigator.of(context).pop(ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Choose from Gallery'),
                  onTap: () => Navigator.of(context).pop(ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.cancel),
                  title: const Text('Cancel'),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          );
        },
      );

      if (source == null) return;

      // Pick image
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      setState(() {
        _selectedImage = File(pickedFile.path);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image selected! Tap "Save Changes" to upload.'),
            backgroundColor: kPrimaryColor,
          ),
        );
      }
    } catch (e) {
      print('❌ Image selection error: $e');
      setState(() {
        _selectedImage = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to select image: $e'),
            backgroundColor: kErrorColor,
          ),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;

      if (user == null) {
        throw Exception('User not found');
      }

      // Initialize API services
      final apiService = ApiService();
      final authenticatedApi = AuthenticatedApiService(apiService, authProvider);
      final profileService = TeacherProfileService(authenticatedApi);

      // Helper function to map board UI value to API value
      String? mapBoardToApi(String? board) {
        if (board == null || board.isEmpty) return null;
        if (board == 'Karachi Board') return 'karachi_board';
        if (board == 'Cambridge') return 'cambridge';
        if (board == 'O-Level') return 'o_level';
        if (board == 'A-Level') return 'a_level';
        return board.toLowerCase().replaceAll(' ', '_');
      }

      // Helper function to map mode UI value to API value
      String? mapModeToApi(String? mode) {
        if (mode == null || mode.isEmpty) return null;
        if (mode == 'Online') return 'online';
        if (mode == 'Offline') return 'offline';
        if (mode == 'Both') return 'both';
        return mode.toLowerCase();
      }

      // Parse fee values
      int? offlineFee = _offlineFeeController.text.isNotEmpty
          ? int.tryParse(_offlineFeeController.text)
          : null;
      int? onlineFee = _onlineFeeController.text.isNotEmpty
          ? int.tryParse(_onlineFeeController.text)
          : null;
      int? packageFee = _packageFeeController.text.isNotEmpty
          ? int.tryParse(_packageFeeController.text)
          : null;

      // Use offline fee as the primary hourly fee
      int? hourlyFee = offlineFee;

      // Parse experience years - try to extract number from text
      int? experienceYears;
      final expText = _bioController.text;
      if (expText.isNotEmpty) {
        // Try to find a number in the experience text
        final match = RegExp(r'(\d+)').firstMatch(expText);
        if (match != null) {
          experienceYears = int.tryParse(match.group(1) ?? '');
        }
      }

      // Convert and compress selected image to base64 if available
      String? imageData;
      if (_selectedImage != null) {
        try {
          imageData = await _compressAndConvertToBase64(_selectedImage!);
          print('📸 Image compressed and converted to base64');
        } catch (e) {
          print('❌ Error converting image: $e');
        }
      }

      // Call API to update profile with teacherId in URL path
      await profileService.updateProfile(
        teacherId: user.id,
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        about: _bioController.text.trim(),
        board: mapBoardToApi(_selectedBoard),
        subjects: _selectedSubjects.isNotEmpty ? _selectedSubjects : null,
        offlineFee: offlineFee,
        onlineFee: onlineFee,
        packageFee: packageFee,
        image: imageData ?? user.profilePicUrl, // Use base64 image or keep existing
      );

      if (mounted) {
        // Update user in provider with new data including profile picture
        final updatedUser = user.copyWith(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          bio: _bioController.text.trim(),
          board: _selectedBoard,
          subjects: _selectedSubjects.isNotEmpty ? _selectedSubjects : null,
          hourlyRate: offlineFee?.toString(),
          profilePicUrl: imageData ?? user.profilePicUrl,
        );
        authProvider.updateUser(updatedUser);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: kPrimaryColor,
          ),
        );

        setState(() {
          _isEditing = false;
          _selectedImage = null; // Clear selected image after save
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Failed to update profile';
        if (e.toString().contains('HttpException')) {
          errorMessage = 'Network error. Please check your connection.';
        } else if (e.toString().contains('Exception:')) {
          errorMessage = e.toString().replaceAll('Exception: ', '');
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: kErrorColor,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('My Account'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Check if user is a tutor/teacher
    final isTutor = user.role == 'teacher' || user.role == 'tutor';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Account'),
        backgroundColor: isTutor ? kPrimaryColor : null,
        foregroundColor: isTutor ? Colors.white : null,
        actions: [
          if (isTutor && !_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _toggleEditMode,
              tooltip: 'Edit Profile',
            )
          else if (isTutor && _isEditing)
            TextButton(
              onPressed: _toggleEditMode,
              child: Text(
                'Cancel',
                style: TextStyle(color: isTutor ? Colors.white : kPrimaryColor),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
              }
            },
          ),
        ],
      ),
      body: isTutor
          ? _buildTutorProfile(user)
          : _buildStudentProfile(user),
    );
  }

  // Tutor Profile with edit capability
  Widget _buildTutorProfile(UserModel user) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Profile Header
          _buildProfileHeader(user),

          // Form Content
          Padding(
            padding: const EdgeInsets.all(kDefaultPadding),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Personal Information Section
                  _buildSectionTitle('Personal Information'),
                  const SizedBox(height: 12),
                  _buildInfoCard([
                    _buildField(
                      label: 'Name',
                      controller: _nameController,
                      icon: Icons.person,
                      enabled: _isEditing,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      label: 'Phone',
                      controller: _phoneController,
                      icon: Icons.phone,
                      enabled: _isEditing,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Phone is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      label: 'Email',
                      controller: _emailController,
                      icon: Icons.email,
                      enabled: false,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      label: 'Address',
                      controller: _addressController,
                      icon: Icons.location_on,
                      enabled: _isEditing,
                      maxLines: 2,
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // About/Bio Section
                  _buildSectionTitle('About / Bio'),
                  const SizedBox(height: 12),
                  _buildInfoCard([
                    _buildField(
                      label: 'Bio',
                      controller: _bioController,
                      icon: Icons.description,
                      enabled: _isEditing,
                      maxLines: 4,
                      hint: 'Tell students about yourself...',
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // Academic Information Section
                  _buildSectionTitle('Academic Information'),
                  const SizedBox(height: 12),
                  _buildInfoCard([
                    _buildBoardSelector(),
                    const SizedBox(height: 16),
                    _buildSubjectsSelector(),
                  ]),

                  const SizedBox(height: 24),

                  // Fee Structure Section
                  _buildSectionTitle('Fee Structure'),
                  const SizedBox(height: 12),
                  _buildInfoCard([
                    Row(
                      children: [
                        Expanded(
                          child: _buildFeeCard(
                            label: 'Offline',
                            controller: _offlineFeeController,
                            icon: Icons.home,
                            color: kPrimaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildFeeCard(
                            label: 'Online',
                            controller: _onlineFeeController,
                            icon: Icons.laptop,
                            color: kSecondaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildFeeCard(
                            label: '9 Month',
                            controller: _packageFeeController,
                            icon: Icons.calendar_month,
                            color: kAccentColor,
                          ),
                        ),
                      ],
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // My Courses Section
                  if (!_isEditing) ...[
                    _buildSectionTitle('My Courses'),
                    const SizedBox(height: 12),
                    _buildMyCoursesSection(),
                    const SizedBox(height: 24),
                  ],

                  // Save Button
                  if (_isEditing)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text(
                                'Save Changes',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Student Profile (Simple view)
  Widget _buildStudentProfile(UserModel user) {
    return SingleChildScrollView(
              padding: const EdgeInsets.all(kDefaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Picture
                  Center(
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: kPrimaryColor,
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                        style: const TextStyle(fontSize: 48, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: kDefaultPadding * 2),

                  // User Info Card
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(kDefaultPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Personal Information',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Divider(),
                          _buildInfoRow('Name', user.name),
                          _buildInfoRow('Email', user.email),
                          _buildInfoRow('Phone', user.phone ?? 'N/A'),
                          _buildInfoRow('Role', user.role.toUpperCase()),
                          if (user.address != null)
                            _buildInfoRow('Address', user.address!),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: kDefaultPadding),

                  // Student/Parent Specific Info
                  if (user.role == 'student') ...[
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(kDefaultPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Student Details',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const Divider(),
                            if (user.grade != null)
                              _buildInfoRow('Grade', user.grade!),
                            if (user.subjects != null && user.subjects!.isNotEmpty)
                              _buildInfoRow('Subjects', user.subjects!.join(', ')),
                          ],
                        ),
                      ),
                    ),
                  ] else if (user.role == 'parent') ...[
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(kDefaultPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Parent Details',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const Divider(),
                            if (user.children != null && user.children!.isNotEmpty)
                              _buildInfoRow('Children', user.children!.map((c) => c.name).join(', ')),
                            _buildInfoRow('Total Children', user.children?.length.toString() ?? '0'),
                          ],
                        ),
                      ),
                    ),
                  ] else if (user.role == 'tutor') ...[
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(kDefaultPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tutor Details',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const Divider(),
                            if (user.qualification != null)
                              _buildInfoRow('Qualification', user.qualification!),
                            if (user.experience != null)
                              _buildInfoRow('Experience', user.experience!),
                            if (user.hourlyRate != null)
                              _buildInfoRow('Hourly Rate', user.hourlyRate!),
                            if (user.subjects != null && user.subjects!.isNotEmpty)
                              _buildInfoRow('Subjects', user.subjects!.join(', ')),
                            if (user.bio != null) ...[
                              const SizedBox(height: 8),
                              Text('Bio:', style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text(user.bio!),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
  }

  Widget _buildProfileHeader(UserModel user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: kPrimaryColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: _buildProfileImage(user),
              ),
              if (_isEditing)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: kAccentColor,
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt, size: 18),
                      color: Colors.white,
                      padding: EdgeInsets.zero,
                      onPressed: _pickAndUploadImage,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            user.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user.email,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Tutor',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: kTextColor,
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool enabled,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? hint,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: kPrimaryColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: kTextColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: TextStyle(
            color: enabled ? kTextColor : kTextLightColor,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: enabled ? Colors.grey.shade50 : Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: kPrimaryColor, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildBoardSelector() {
    final boards = ['Karachi Board', 'Cambridge', 'O-Level', 'A-Level'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.school, size: 18, color: kPrimaryColor),
            const SizedBox(width: 8),
            const Text(
              'Board',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: kTextColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // When NOT editing, show only the selected board as a single chip
        // When editing, show all boards as selectable options
        if (!_isEditing) ...[
          // View mode - show only selected board
          if (_selectedBoard != null && _selectedBoard!.isNotEmpty)
            Chip(
              label: Text(_selectedBoard!),
              backgroundColor: kPrimaryColor,
              labelStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            Text(
              'Not specified',
              style: TextStyle(
                color: kTextLightColor,
                fontSize: 14,
              ),
            ),
        ] else ...[
          // Edit mode - show all boards as selectable options
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: boards.map((board) {
              final isSelected = _selectedBoard == board;
              return ChoiceChip(
                label: Text(board),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedBoard = selected ? board : null;
                  });
                },
                selectedColor: kPrimaryColor,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : kTextColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                backgroundColor: Colors.grey.shade100,
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildSubjectsSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.book, size: 18, color: kPrimaryColor),
            const SizedBox(width: 8),
            const Text(
              'Subjects',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: kTextColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_isEditing)
          MultiSelectChipField(
            items: kSubjectList,
            title: 'Select Subjects',
            initialValue: _selectedSubjects,
            onConfirm: (values) {
              setState(() {
                _selectedSubjects = values;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select at least one subject';
              }
              return null;
            },
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _selectedSubjects.map((subject) {
              return Chip(
                label: Text(subject),
                backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
                labelStyle: const TextStyle(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildFeeCard({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            enabled: _isEditing,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _isEditing ? color : kTextLightColor,
            ),
            decoration: InputDecoration(
              hintText: '0',
              hintStyle: TextStyle(
                color: color.withValues(alpha: 0.5),
                fontWeight: FontWeight.normal,
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: color.withValues(alpha: 0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: color, width: 2),
              ),
            ),
            validator: (value) {
              if (_isEditing && value != null && value.isNotEmpty) {
                if (int.tryParse(value) == null) {
                  return 'Invalid';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: 4),
          Text(
            'Rs.',
            style: TextStyle(
              fontSize: 10,
              color: color.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: kTextColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: kTextLightColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyCoursesSection() {
    if (_isLoadingCourses) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_courses.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(kDefaultBorderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              Icons.school_outlined,
              size: 60,
              color: kTextLightColor.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'No Courses Yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: kTextColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your first course to start teaching',
              textAlign: TextAlign.center,
              style: TextStyle(color: kTextLightColor, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddCourseScreen(),
                  ),
                ).then((_) => _loadCourses());
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Course'),
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Header with View All button
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kPrimaryColor.withValues(alpha: 0.1),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(kDefaultBorderRadius),
              topRight: Radius.circular(kDefaultBorderRadius),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.school, color: kPrimaryColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '${_courses.length} Course${_courses.length == 1 ? '' : 's'} Offered',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: kPrimaryColor,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddCourseScreen(),
                        ),
                      ).then((_) => _loadCourses());
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                    style: TextButton.styleFrom(
                      foregroundColor: kPrimaryColor,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyCourseListScreen(),
                        ),
                      ).then((_) => _loadCourses());
                    },
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text('View All'),
                    style: TextButton.styleFrom(
                      foregroundColor: kPrimaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Course List (show first 3)
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(kDefaultBorderRadius),
              bottomRight: Radius.circular(kDefaultBorderRadius),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _courses.length > 3 ? 3 : _courses.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: Colors.grey.withValues(alpha: 0.2),
            ),
            itemBuilder: (context, index) {
              final course = _courses[index];
              return _buildCourseListItem(course);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCourseListItem(CourseModel course) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailScreen(course: course),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Course Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kSecondaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.book,
                color: kSecondaryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),

            // Course Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: kTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        course.subject,
                        style: const TextStyle(
                          color: kPrimaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          course.classLevel,
                          style: const TextStyle(
                            color: kPrimaryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.payments, size: 14, color: kTextLightColor),
                      const SizedBox(width: 4),
                      Text(
                        'Rs. ${course.hourlyFee.toStringAsFixed(0)}/hr',
                        style: const TextStyle(
                          color: kTextLightColor,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.timer, size: 14, color: kTextLightColor),
                      const SizedBox(width: 4),
                      Text(
                        '${course.totalCreditHours} hrs',
                        style: const TextStyle(
                          color: kTextLightColor,
                          fontSize: 12,
                        ),
                      ),
                      if (course.studentCount != null) ...[
                        const SizedBox(width: 12),
                        const Icon(Icons.people, size: 14, color: kTextLightColor),
                        const SizedBox(width: 4),
                        Text(
                          '${course.studentCount}',
                          style: const TextStyle(
                            color: kTextLightColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Arrow
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: kTextLightColor,
            ),
          ],
        ),
      ),
    );
  }
}