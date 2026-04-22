import 'package:flutter/material.dart';
import 'package:student_tutor_app/utils/constants.dart';

class AboutTab extends StatelessWidget {
  final String bio;
  final String hourlyRate;
  final List<String> subjects;

  const AboutTab({
    super.key,
    required this.bio,
    required this.hourlyRate,
    required this.subjects,
  });

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: kTextColor,
      ),
    );
  }

  Widget _buildSubjectsList(BuildContext context, List<String> subjects) {
    return Wrap(
      spacing: 8.0, // Space between chips
      runSpacing: 8.0, // Space between lines of chips
      children: subjects
          .map((subject) => Chip(
        label: Text(subject, style: const TextStyle(color: Colors.white)),
        backgroundColor: kPrimaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      ))
          .toList(),
    );
  }

  Widget _buildRateCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(kDefaultPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: kPrimaryColor.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hourly Rate',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: kTextLightColor,
              fontWeight: FontWeight.normal,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hourlyRate,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: kAccentColor,
                  fontSize: 32,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Text(
                  '/ hr',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: kTextLightColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'This rate applies to most subjects. Discounts available for packages.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: kTextLightColor),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(kDefaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Bio/About Section
          _buildSectionTitle(context, 'Tutor Bio'),
          const SizedBox(height: 12),
          Text(
            bio,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: kTextLightColor, height: 1.6),
          ),
          const SizedBox(height: kDefaultPadding * 1.5),

          // 2. Hourly Rate Card
          _buildSectionTitle(context, 'Pricing'),
          const SizedBox(height: 12),
          _buildRateCard(context),
          const SizedBox(height: kDefaultPadding * 1.5),

          // 3. Subjects Taught
          _buildSectionTitle(context, 'Expertise'),
          const SizedBox(height: 12),
          _buildSubjectsList(context, subjects),
          const SizedBox(height: kDefaultPadding),
        ],
      ),
    );
  }
}