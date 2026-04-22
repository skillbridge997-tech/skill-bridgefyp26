import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:student_tutor_app/models/user_model.dart';
import 'package:student_tutor_app/utils/constants.dart';
import 'package:student_tutor_app/widgets/tutor/about_tab.dart';
import 'package:student_tutor_app/widgets/tutor/courses_tab.dart';
import 'package:student_tutor_app/widgets/tutor/reviews_tab.dart';

class TutorProfileScreen extends StatelessWidget {
  final UserModel tutor;

  const TutorProfileScreen({super.key, required this.tutor});

  // Helper method to get profile image - supports both URL and base64
  ImageProvider? _getProfileImage(String? imageUrl, String name) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return null;
    }

    // Check if it's a base64 image
    if (imageUrl.startsWith('data:image')) {
      try {
        // Extract base64 string after the comma
        final base64String = imageUrl.split(',').last;
        final bytes = base64Decode(base64String);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ Error decoding base64 image: $e');
        return null;
      }
    }

    // It's a URL
    return NetworkImage(imageUrl);
  }

  // Helper method to build background image - supports both URL and base64
  Widget _buildBackgroundImage() {
    final imageUrl = tutor.profilePicUrl;

    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(color: kAccentColor);
    }

    // Check if it's a base64 image
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',').last;
        final bytes = base64Decode(base64String);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(color: kAccentColor),
        );
      } catch (e) {
        print('❌ Error decoding base64 background image: $e');
        return Container(color: kAccentColor);
      }
    }

    // It's a URL
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(color: kAccentColor),
    );
  }

  Widget _buildInfoChip(BuildContext context, {required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: kPrimaryColor, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: kTextColor),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(BuildContext context) {
    final rating = tutor.avgRating ?? 0.0;
    final reviewCount = tutor.totalRatings ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: kAccentColor,
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Colors.white, size: 20),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const Text(
            ' (',
            style: TextStyle(color: Colors.white70),
          ),
          Text(
            '$reviewCount review${reviewCount == 1 ? '' : 's'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
          const Text(
            ')',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Debug: Log all tutor data to see what's being received
    print('🔍 TutorProfileScreen - Tutor Data Debug:');
    print('   ID: ${tutor.id}');
    print('   Name: ${tutor.name}');
    print('   Email: ${tutor.email}');
    print('   Bio: ${tutor.bio}');
    print('   Qualification: ${tutor.qualification}');
    print('   Experience: ${tutor.experience}');
    print('   HourlyRate: ${tutor.hourlyRate}');
    print('   Board: ${tutor.board}');
    print('   Mode: ${tutor.mode}');
    print('   Classes: ${tutor.classes}');
    print('   Subjects: ${tutor.subjects}');
    print('   CityArea: ${tutor.cityArea}');
    print('   Address: ${tutor.address}');
    print('   AvgRating: ${tutor.avgRating}');
    print('   TotalRatings: ${tutor.totalRatings}');
    print('   ProfilePicUrl: ${tutor.profilePicUrl}');

    // Extract tutor data with defaults
    final String qualificationText = tutor.qualification ?? 'Qualification Not Specified';
    final String experienceText = tutor.experience ?? '0';
    final String addressText = tutor.cityArea ?? tutor.address ?? 'Location Not Set';
    final List<String> tutorSubjects = tutor.subjects ?? ['General Studies'];
    final String boardText = tutor.board ?? '';
    final String modeText = tutor.mode ?? '';
    final List<String> classesText = tutor.classes ?? [];

    // Format hourly rate - handle both string and number values
    String hourlyRateText = 'N/A';
    if (tutor.hourlyRate != null && tutor.hourlyRate!.isNotEmpty) {
      // Remove any existing "Rs." prefix and format
      String rate = tutor.hourlyRate!.replaceAll('Rs.', '').replaceAll('rs.', '').trim();
      hourlyRateText = rate;
    }

    // Debug: Log formatted values being passed to AboutTab
    print('📤 TutorProfileScreen - Passing to AboutTab:');
    print('   bio: ${tutor.bio}');
    print('   hourlyRate: $hourlyRateText');
    print('   subjects: $tutorSubjects');
    print('   board: $boardText');
    print('   classes: $classesText');
    print('   mode: $modeText');
    print('   experience: $experienceText');


    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        body: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[
              SliverAppBar(
                expandedHeight: 320.0,
                floating: false,
                pinned: true,
                backgroundColor: kPrimaryColor,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.share, color: Colors.white),
                    onPressed: () {
                      // Handle share action
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  titlePadding: const EdgeInsets.only(bottom: 16),
                  title: Text(
                    innerBoxIsScrolled ? tutor.name : '',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background Image or Placeholder - supports both URL and base64
                      _buildBackgroundImage(),
                      // Gradient Overlay for readability
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              Colors.black54,
                              Colors.black26,
                              Colors.transparent,
                              kBackgroundColor,
                            ],
                            stops: [0.0, 0.4, 0.6, 1.0],
                          ),
                        ),
                      ),
                      // Profile Content Overlay
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 50,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Profile Picture - supports both URL and base64
                              CircleAvatar(
                                radius: 45,
                                backgroundColor: Colors.white,
                                child: tutor.profilePicUrl != null && tutor.profilePicUrl!.isNotEmpty
                                    ? CircleAvatar(
                                        radius: 42,
                                        backgroundColor: kAccentColor,
                                        backgroundImage: _getProfileImage(tutor.profilePicUrl, tutor.name),
                                        onBackgroundImageError: (exception, stackTrace) {
                                          print('❌ Error loading profile image: $exception');
                                        },
                                      )
                                    : CircleAvatar(
                                        radius: 42,
                                        backgroundColor: kAccentColor,
                                        child: Text(
                                          tutor.name.isNotEmpty ? tutor.name[0].toUpperCase() : 'T',
                                          style: const TextStyle(fontSize: 32, color: Colors.white),
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 8),
                              // Tutor Name
                              Text(
                                tutor.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      offset: Offset(0, 1),
                                      blurRadius: 3.0,
                                      color: Colors.black45,
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              // Rating Bar
                              _buildRatingBar(context),
                              const SizedBox(height: 12),
                              // Info Chips
                              Wrap(
                                spacing: 8.0,
                                runSpacing: 6.0,
                                alignment: WrapAlignment.center,
                                children: [
                                  _buildInfoChip(context, icon: Icons.school_rounded, text: qualificationText),
                                  _buildInfoChip(context, icon: Icons.work_history_rounded, text: '$experienceText Exp'),
                                  _buildInfoChip(context, icon: Icons.location_on_rounded, text: addressText),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                bottom: const PreferredSize(
                  preferredSize: Size.fromHeight(50.0),
                  child: Material(
                    color: kBackgroundColor,
                    child: TabBar(
                      indicatorColor: kAccentColor,
                      labelColor: kPrimaryColor,
                      unselectedLabelColor: kTextLightColor,
                      tabs: [
                        Tab(text: 'About'),
                        Tab(text: 'Courses'),
                        Tab(text: 'Reviews'),
                      ],
                    ),
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              // About Tab
              AboutTab(
                bio: tutor.bio ?? 'This tutor has not provided a biography yet.',
                hourlyRate: hourlyRateText,
                subjects: tutorSubjects,
                board: boardText.isNotEmpty ? boardText : null,
                classes: classesText.isNotEmpty ? classesText : null,
                mode: modeText.isNotEmpty ? modeText : null,
                experience: experienceText != '0' ? experienceText : null,
              ),
              // Courses Tab
              CoursesTab(teacherId: tutor.id),
              // Reviews Tab
              ReviewTab(
                teacherId: tutor.id,
                avgRating: tutor.avgRating,
                totalRatings: tutor.totalRatings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}