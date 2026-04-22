import 'package:flutter/material.dart';
import 'package:student_tutor_app/utils/constants.dart';

class ReviewTab extends StatelessWidget {
  const ReviewTab({super.key});

  final List<Map<String, dynamic>> mockReviews = const [
    {
      'name': 'Sarah K.',
      'rating': 5.0,
      'date': 'Oct 20, 2025',
      'comment': 'Amazing tutor! Very patient and helped me understand complex Calculus concepts easily. Highly recommended.',
      'avatar': 'https://placehold.co/40x40/673AB7/FFFFFF?text=S',
    },
    {
      'name': 'John B.',
      'rating': 4.5,
      'date': 'Sep 15, 2025',
      'comment': 'Great teaching style. Punctual and always prepared. My grades improved significantly after just a month.',
      'avatar': 'https://placehold.co/40x40/FF9800/FFFFFF?text=J',
    },
    {
      'name': 'Emma W.',
      'rating': 5.0,
      'date': 'Aug 01, 2025',
      'comment': 'The best for Physics. Provides real-world examples that make the subject come alive. Five stars!',
      'avatar': 'https://placehold.co/40x40/2196F3/FFFFFF?text=E',
    },
  ];

  Widget _buildReviewItem(BuildContext context, Map<String, dynamic> review) {
    return Container(
      padding: const EdgeInsets.all(kDefaultPadding * 0.75),
      margin: const EdgeInsets.only(bottom: kDefaultPadding * 0.75),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Avatar, Name, Date
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  review['avatar'],
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => CircleAvatar(
                    backgroundColor: kPrimaryColor.withOpacity(0.5),
                    child: Text(review['name'][0], style: const TextStyle(color: Colors.white)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review['name'],
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: kTextColor),
                    ),
                    Text(
                      review['date'],
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: kTextLightColor),
                    ),
                  ],
                ),
              ),
              // Rating
              Row(
                children: [
                  const Icon(Icons.star_rounded, color: kRatingColor, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    review['rating'].toString(),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: kTextColor),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFEEEEEE)),
          // Comment Body
          Text(
            review['comment'],
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: kTextLightColor, height: 1.4),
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
        children: mockReviews.map((review) => _buildReviewItem(context, review)).toList(),
      ),
    );
  }
}