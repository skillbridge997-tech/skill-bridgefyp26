import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/models/user_model.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/services/api_service.dart';
import 'package:student_tutor_app/services/authenticated_api_service.dart';
import 'package:student_tutor_app/services/image_upload_service.dart';
import 'package:student_tutor_app/services/teacher_profile_service.dart';
import 'package:student_tutor_app/utils/constants.dart';
import 'package:student_tutor_app/widgets/multi_select_chip.dart';

class TutorEditProfileScreen extends StatefulWidget {
  static const routeName = '/tutor-edit-profile';

  const TutorEditProfileScreen({super.key});

  @override
  State<TutorEditProfileScreen> createState() => _TutorEditProfileScreenState();
}

class _TutorEditProfileScreenState extends State<TutorEditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isEditing = false;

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
  String? _uploadedImageUrl;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).user;

    // Initialize controllers with current user data
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _addressController = TextEditingController(text: user?.address ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    _offlineFeeController = TextEditingController(text: user?.hourlyRate ?? '');
    _onlineFeeController = TextEditingController(text: '');
    _packageFeeController = TextEditingController(text: '');

    // Initialize selections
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
        _isLoading = true;
      });

      // Upload image
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      if (token == null) {
        throw Exception('User not authenticated');
      }

      final imageUploadService = ImageUploadService();
      final imageUrl = await imageUploadService.uploadImage(
        imageFile: _selectedImage!,
        token: token,
      );

      setState(() {
        _uploadedImageUrl = imageUrl;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile picture uploaded successfully!'),
            backgroundColor: kPrimaryColor,
          ),
        );
      }
    } catch (e) {
      print('❌ Image upload error: $e');
      setState(() {
        _isLoading = false;
        _selectedImage = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload image: $e'),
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
      final teacherId = authProvider.user?.id;

      if (teacherId == null) {
        throw Exception('User not logged in');
      }

      print('💾 Saving profile for teacher ID: $teacherId');

      // Initialize the API service and authenticated API service
      final apiService = ApiService();
      final authenticatedApiService = AuthenticatedApiService(
        apiService,
        authProvider,
      );

      // Initialize the teacher profile service
      final teacherService = TeacherProfileService(authenticatedApiService);

      // Parse fee values
      int? offlineFee = _offlineFeeController.text.trim().isNotEmpty
          ? int.tryParse(_offlineFeeController.text.trim())
          : null;
      int? onlineFee = _onlineFeeController.text.trim().isNotEmpty
          ? int.tryParse(_onlineFeeController.text.trim())
          : null;
      int? packageFee = _packageFeeController.text.trim().isNotEmpty
          ? int.tryParse(_packageFeeController.text.trim())
          : null;

      // Call the API to update profile with all fields including phone, fees, and image
      final response = await teacherService.updateProfile(
        teacherId: teacherId,
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        about: _bioController.text.trim(),
        board: _selectedBoard,
        subjects: _selectedSubjects.isNotEmpty ? _selectedSubjects : null,
        offlineFee: offlineFee,
        onlineFee: onlineFee,
        packageFee: packageFee,
        image: _uploadedImageUrl, // Include uploaded image URL
      );

      print('✅ Profile update response: $response');

      // Update the user in the auth provider with the new data
      if (response['success'] == true) {
        // Create updated user model with the new data
        final updatedUser = authProvider.user!.copyWith(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          bio: _bioController.text.trim(),
          board: _selectedBoard,
          subjects: _selectedSubjects.isNotEmpty ? _selectedSubjects : null,
          hourlyRate: offlineFee?.toString(),
          profilePicUrl: _uploadedImageUrl ?? authProvider.user!.profilePicUrl,
        );

        // Update in provider
        authProvider.updateUser(updatedUser);

        print('✅ User data updated in provider');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: kPrimaryColor,
          ),
        );
        setState(() {
          _isEditing = false;
        });
      }
    } catch (e) {
      print('❌ Profile update error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile: $e'),
            backgroundColor: kErrorColor,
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
    final user = Provider.of<AuthProvider>(context).user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Profile')),
        body: const Center(child: Text('User not found')),
      );
    }

    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        title: const Text('My Profile'),
        elevation: 0,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _toggleEditMode,
              tooltip: 'Edit Profile',
            )
          else
            TextButton(
              onPressed: _toggleEditMode,
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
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
                        enabled: false, // Email can't be changed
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
                      // Board Selection
                      _buildBoardSelector(),
                      const SizedBox(height: 16),

                      // Subjects Selection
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
          // Profile Picture
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 47,
                  backgroundImage: _selectedImage != null
                      ? FileImage(_selectedImage!)
                      : (_uploadedImageUrl != null
                          ? NetworkImage(_uploadedImageUrl!)
                          : (user.profilePicUrl != null
                              ? NetworkImage(user.profilePicUrl!)
                              : null)) as ImageProvider?,
                  child: _selectedImage == null &&
                         _uploadedImageUrl == null &&
                         user.profilePicUrl == null
                      ? Text(
                          user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: kPrimaryColor,
                          ),
                        )
                      : null,
                ),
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _isEditing ? color : kTextLightColor,
            ),
            decoration: InputDecoration(
              prefix: const Text('Rs. '),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
        ],
      ),
    );
  }
}

