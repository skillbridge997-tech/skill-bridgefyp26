import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/models/course_model.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/services/course_service.dart';
import 'package:student_tutor_app/utils/constants.dart';

class AddCourseScreen extends StatefulWidget {
  static const routeName = '/add-course';
  final CourseModel? course;

  const AddCourseScreen({super.key, this.course});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _subjectController = TextEditingController();
  final _hourlyFeeController = TextEditingController();
  final _totalCreditHoursController = TextEditingController();
  final _demoVideoUrlController = TextEditingController();

  String? _selectedClassLevel;
  DateTime? _startDate;
  DateTime? _endDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  bool _isLoading = false;
  final CourseService _courseService = CourseService();

  // Class level options
  final List<String> _classLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Expert',
  ];

  // Days of week selection
  final List<String> _daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];
  final Set<String> _selectedDays = {};

  @override
  void initState() {
    super.initState();
    if (widget.course != null) {
      _initializeWithCourse(widget.course!);
    }
  }

  void _initializeWithCourse(CourseModel course) {
    _titleController.text = course.title;
    _descriptionController.text = course.description;
    _subjectController.text = course.subject;
    _hourlyFeeController.text = course.hourlyFee.toStringAsFixed(0); // Removing decimal for display if integer
    _totalCreditHoursController.text = course.totalCreditHours.toString();
    if (course.demoVideoUrl != null) {
      _demoVideoUrlController.text = course.demoVideoUrl!;
    }
    
    // Check if class level is in our list, otherwise default or add it?
    // Assuming standard levels. If not found, it might show blank or error.
    if (_classLevels.contains(course.classLevel)) {
      _selectedClassLevel = course.classLevel;
    } else {
      _selectedClassLevel = _classLevels.first; // Default or maybe add the new one
      // If we want to support custom levels, we'd need to update _classLevels
      if (course.classLevel.isNotEmpty) {
          if (!_classLevels.contains(course.classLevel)) {
             // For now, let's just stick to the list or use the value if we change dropdown to allow custom
             // But DropdownButtonFormField requires value to be in items.
             // We'll leave it as is, hopefully data matches.
          }
      }
    }

    // Parse dates (Assuming YYYY-MM-DD)
    try {
        _startDate = DateTime.parse(course.startDate);
        _endDate = DateTime.parse(course.endDate);
    } catch(e) { 
        print('Error parsing dates: $e');
    }

    // Parse times (Assuming HH:MM)
    _startTime = _parseTime(course.startTime);
    _endTime = _parseTime(course.endTime);

    // Class days
    final days = course.classDays.split(',').map((e) => e.trim()).toList();
    _selectedDays.addAll(days);
  }

  TimeOfDay? _parseTime(String timeStr) {
     try {
       // Handles HH:MM
       if (timeStr.contains(':')) {
           final parts = timeStr.split(':');
           return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
       }
     } catch(e) { 
         print('Error parsing time: $e');
     }
     return null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _subjectController.dispose();
    _hourlyFeeController.dispose();
    _totalCreditHoursController.dispose();
    _demoVideoUrlController.dispose();
    super.dispose();
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _displayTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _displayDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)), // Allow past dates for editing
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kPrimaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kPrimaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _selectStartTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kPrimaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  Future<void> _selectEndTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _endTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: kPrimaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  void _toggleDay(String day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        _selectedDays.remove(day);
      } else {
        _selectedDays.add(day);
      }
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedClassLevel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a class level'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a start date'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    if (_endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an end date'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one class day'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    if (_startTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a start time'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    if (_endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an end time'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    // Validate that end date is after start date
    if (_endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End date must be after start date'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    // Validate that end time is after start time
    // Only if on the same day? But classes are usually recurring. 
    // Usually classes don't span midnight, so end > start in time of day.
    final startMinutes = _startTime!.hour * 60 + _startTime!.minute;
    final endMinutes = _endTime!.hour * 60 + _endTime!.minute;

    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be after start time'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token;

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Create course object
      final course = CourseModel(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        subject: _subjectController.text.trim(),
        classLevel: _selectedClassLevel!,
        startDate: _formatDate(_startDate!),
        endDate: _formatDate(_endDate!),
        classDays: _selectedDays.join(', '),
        startTime: _formatTimeOfDay(_startTime!),
        endTime: _formatTimeOfDay(_endTime!),
        hourlyFee: double.parse(_hourlyFeeController.text.trim()),
        totalCreditHours: int.parse(_totalCreditHoursController.text.trim()),
        demoVideoUrl: _demoVideoUrlController.text.trim().isNotEmpty 
            ? _demoVideoUrlController.text.trim() 
            : null,
      );

      if (widget.course != null && widget.course!.id != null) {
        // Update existing course
        await _courseService.updateCourse(token, widget.course!.id!, course);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Course updated successfully!'),
              backgroundColor: kSecondaryColor,
            ),
          );
        }
      } else {
        // Add new course
        await _courseService.addCourse(token, course);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Course added successfully!'),
              backgroundColor: kSecondaryColor,
            ),
          );
        }
      }

      // Navigate back
      if (mounted) {
        Navigator.of(context).pop(true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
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
    final isEditing = widget.course != null;
    
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Course' : 'Add New Course'),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kDefaultPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title Field
                _buildSectionTitle('Course Title'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  decoration: _buildInputDecoration(
                    hint: 'e.g., Advanced Mathematics',
                    icon: Icons.title,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a course title';
                    }
                    if (value.trim().length < 3) {
                      return 'Title must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: kDefaultPadding * 1.5),

                // Description Field
                _buildSectionTitle('Description'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  decoration: _buildInputDecoration(
                    hint: 'Describe your course...',
                    icon: Icons.description,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a description';
                    }
                    if (value.trim().length < 10) {
                      return 'Description must be at least 10 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: kDefaultPadding * 1.5),
                
                // Demo Video URL Field
                _buildSectionTitle('Demo Video (YouTube URL)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _demoVideoUrlController,
                  decoration: _buildInputDecoration(
                    hint: 'e.g., https://www.youtube.com/watch?v=...',
                    icon: Icons.video_library,
                  ),
                  validator: (value) {
                    if (value != null && value.trim().isNotEmpty) {
                      final youtubeRegex = RegExp(r'^(https?\:\/\/)?((www\.)?youtube\.com|youtu\.?be)\/.+$');
                      if (!youtubeRegex.hasMatch(value.trim())) {
                        return 'Please enter a valid YouTube URL';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: kDefaultPadding * 1.5),

                // Subject and Class Level Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Subject'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _subjectController,
                            decoration: _buildInputDecoration(
                              hint: 'e.g., Math',
                              icon: Icons.subject,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Required';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Level'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _selectedClassLevel,
                            decoration: _buildInputDecoration(
                              hint: 'Select',
                              icon: Icons.school,
                            ),
                            items: _classLevels.map((level) {
                              return DropdownMenuItem(
                                value: level,
                                child: Text(level),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedClassLevel = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: kDefaultPadding * 1.5),

                // Start and End Date Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Start Date'),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _selectStartDate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today, color: kPrimaryColor, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _startDate != null
                                          ? _displayDate(_startDate!)
                                          : 'Select date',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: _startDate != null ? kTextColor : kTextLightColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('End Date'),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _selectEndDate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today, color: kPrimaryColor, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _endDate != null
                                          ? _displayDate(_endDate!)
                                          : 'Select date',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: _endDate != null ? kTextColor : kTextLightColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: kDefaultPadding * 1.5),

                // Class Days Selection
                _buildSectionTitle('Class Days'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _daysOfWeek.map((day) {
                      final isSelected = _selectedDays.contains(day);
                      return FilterChip(
                        label: Text(
                          day.substring(0, 3),
                          style: TextStyle(
                            color: isSelected ? Colors.white : kTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (_) => _toggleDay(day),
                        backgroundColor: Colors.grey[200],
                        selectedColor: kPrimaryColor,
                        checkmarkColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: kDefaultPadding * 1.5),

                // Start and End Time Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Start Time'),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _selectStartTime,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.access_time, color: kPrimaryColor, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _startTime != null
                                          ? _displayTimeOfDay(_startTime!)
                                          : 'Select time',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: _startTime != null ? kTextColor : kTextLightColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('End Time'),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _selectEndTime,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.access_time, color: kPrimaryColor, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _endTime != null
                                          ? _displayTimeOfDay(_endTime!)
                                          : 'Select time',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: _endTime != null ? kTextColor : kTextLightColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: kDefaultPadding * 1.5),

                // Hourly Fee and Credit Hours Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Hourly Fee (Rs.)'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _hourlyFeeController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                            ],
                            decoration: _buildInputDecoration(
                              hint: '500',
                              icon: Icons.payments,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Required';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalid';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Credit Hours'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _totalCreditHoursController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: _buildInputDecoration(
                              hint: '40',
                              icon: Icons.timer,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Required';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Invalid';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: kDefaultPadding * 2),

                // Submit Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                    ),
                    elevation: 2,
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
                      : Text(
                          isEditing ? 'Update Course' : 'Add Course',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: kTextColor,
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: kPrimaryColor),
      fillColor: Colors.white,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        borderSide: const BorderSide(color: Colors.white),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        borderSide: const BorderSide(color: kPrimaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        borderSide: const BorderSide(color: kErrorColor),
      ),
    );
  }
}
