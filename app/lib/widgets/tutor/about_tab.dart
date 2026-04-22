import 'package:flutter/material.dart';
import 'package:student_tutor_app/utils/constants.dart';

class AboutTab extends StatelessWidget {
  final String bio;
  final String hourlyRate;
  final List<String> subjects;
  final String? board;
  final List<String>? classes;
  final String? mode;
  final String? experience;

  const AboutTab({
    super.key,
    required this.bio,
    required this.hourlyRate,
    required this.subjects,
    this.board,
    this.classes,
    this.mode,
    this.experience,
  });

  @override
  Widget build(BuildContext context) {
    // Debug: Log all values received by AboutTab
    print('📋 AboutTab - Received values:');
    print('   bio: $bio');
    print('   hourlyRate: $hourlyRate');
    print('   subjects: $subjects');
    print('   board: $board');
    print('   classes: $classes');
    print('   mode: $mode');
    print('   experience: $experience');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(kDefaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bio Section
          Text(
            'About',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            bio,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kTextLightColor,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 20),

          // Stats Section (Hourly Rate, Response Time, Session Completed)
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  icon: Icons.payments_rounded,
                  label: 'Hourly Rate',
                  value: hourlyRate.isNotEmpty ? 'Rs. $hourlyRate' : 'Rs. N/A',
                  color: kAccentColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  context,
                  icon: Icons.access_time_rounded,
                  label: 'Response Time',
                  value: '< 2 hrs',
                  color: kSecondaryColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  context,
                  icon: Icons.check_circle_rounded,
                  label: 'Sessions',
                  value: '45+',
                  color: kPrimaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Subjects Section
          Text(
            'Subjects',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: subjects.map((subject) {
              return Chip(
                label: Text(subject),
                backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
                labelStyle: TextStyle(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.w500,
                ),
                side: BorderSide(color: kPrimaryColor.withValues(alpha: 0.3)),
              );
            }).toList(),
          ),

          // Classes Section
          if (classes != null && classes!.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Classes',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: kTextColor,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: classes!.map((cls) {
                return Chip(
                  label: Text('Class $cls'),
                  backgroundColor: kSecondaryColor.withValues(alpha: 0.1),
                  labelStyle: TextStyle(
                    color: kSecondaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                  side: BorderSide(color: kSecondaryColor.withValues(alpha: 0.3)),
                );
              }).toList(),
            ),
          ],

          // Additional Info Grid
          const SizedBox(height: 20),
          Text(
            'Additional Information',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(context, 'Board', board ?? 'Not specified'),
          const SizedBox(height: 8),
          _buildInfoRow(context, 'Mode', mode ?? 'Not specified'),
          const SizedBox(height: 8),
          _buildInfoRow(context, 'Experience', experience != null ? '$experience years' : 'Not specified'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: kTextLightColor,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: kTextColor,
              ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kTextLightColor,
                  fontSize: 11,
                ),
          ),
        ],
      ),
    );
  }
}

