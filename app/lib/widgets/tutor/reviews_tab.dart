import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/models/rating_model.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/services/rating_service.dart';
import 'package:student_tutor_app/utils/constants.dart';

class ReviewTab extends StatefulWidget {
  final String teacherId;
  final double? avgRating;
  final int? totalRatings;

  const ReviewTab({
    super.key,
    required this.teacherId,
    this.avgRating,
    this.totalRatings,
  });

  @override
  State<ReviewTab> createState() => _ReviewTabState();
}

class _ReviewTabState extends State<ReviewTab> {
  final RatingService _ratingService = RatingService();
  List<RatingModel> _reviews = [];
  bool _isLoading = true;
  RatingModel? _myRating; // Current user's rating for this teacher
  bool _isEnrolled = false;
  String? _error;

  // Stats from API
  double _avgRating = 0.0;
  int _totalRatings = 0;

  @override
  void initState() {
    super.initState();
    _loadReviews();
    _checkRatingStatus();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final response = await _ratingService.getTeacherRatingsWithStats(
        widget.teacherId,
        token: authProvider.token,
      );
      setState(() {
        _reviews = response.ratings;
        _avgRating = response.averageRating;
        _totalRatings = response.totalRatings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
        // Use widget props as fallback
        _avgRating = widget.avgRating ?? 0.0;
        _totalRatings = widget.totalRatings ?? 0;
      });
    }
  }

  Future<void> _checkRatingStatus() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.token == null || authProvider.user?.role != 'student') {
      return;
    }

    try {
      // Check if student has rated this teacher
      final hasRated = await _ratingService.hasStudentRatedTeacher(
        token: authProvider.token!,
        teacherId: widget.teacherId,
      );

      // Check if student is enrolled with this teacher
      final isEnrolled = await _ratingService.isStudentEnrolledWithTeacher(
        token: authProvider.token!,
        teacherId: widget.teacherId,
      );

      // If student has rated, get their rating details for edit/delete
      RatingModel? myRating;
      if (hasRated) {
        myRating = await _ratingService.getMyRatingForTeacher(
          token: authProvider.token!,
          teacherId: widget.teacherId,
        );
      }

      setState(() {
        _myRating = myRating;
        _isEnrolled = isEnrolled;
      });
    } catch (e) {
      // Ignore errors for status check
    }
  }

  void _showAddRatingDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddRatingBottomSheet(
        teacherId: widget.teacherId,
        onRatingSubmitted: () {
          _loadReviews();
          _checkRatingStatus();
        },
      ),
    );
  }

  void _showEditRatingDialog() {
    if (_myRating == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddRatingBottomSheet(
        teacherId: widget.teacherId,
        existingRating: _myRating,
        onRatingSubmitted: () {
          _loadReviews();
          _checkRatingStatus();
        },
      ),
    );
  }

  Future<void> _deleteMyRating() async {
    if (_myRating?.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Rating'),
        content: const Text('Are you sure you want to delete your rating?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: kErrorColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await _ratingService.deleteRating(
        token: authProvider.token!,
        ratingId: _myRating!.id!,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rating deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
        _loadReviews();
        _checkRatingStatus();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete rating: ${e.toString().replaceAll('Exception:', '').replaceAll('HttpException:', '')}'),
            backgroundColor: kErrorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isStudent = authProvider.user?.role == 'student';
    final hasRated = _myRating != null;
    final canRate = isStudent && _isEnrolled && !hasRated;

    return RefreshIndicator(
      onRefresh: () async {
        await _loadReviews();
        await _checkRatingStatus();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reviews Header with Stats
            _buildReviewStats(context),
            const SizedBox(height: 16),

            // Add Rating Button (only for enrolled students who haven't rated)
            if (isStudent) _buildRatingSection(canRate, hasRated),
            const SizedBox(height: 24),

            // Reviews List Header
            Text(
              'Student Reviews',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: kTextColor,
                  ),
            ),
            const SizedBox(height: 16),

            // Reviews Content
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: kErrorColor),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load reviews',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _loadReviews,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_reviews.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      Icon(Icons.rate_review_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No reviews yet',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: kTextLightColor,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Be the first to review this teacher!',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: kTextLightColor,
                            ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._reviews.map((review) => _buildReviewItem(context, review)),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingSection(bool canRate, bool hasRated) {
    if (canRate) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kPrimaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(kDefaultBorderRadius),
          border: Border.all(color: kPrimaryColor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.star_border, color: kPrimaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rate this teacher',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Share your experience with other students',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: kTextLightColor,
                        ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _showAddRatingDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Add Rating'),
            ),
          ],
        ),
      );
    } else if (hasRated && _myRating != null) {
      // Show user's own rating with edit/delete options
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(kDefaultBorderRadius),
          border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Rating',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < _myRating!.rating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: Colors.amber,
                            size: 20,
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                // Edit button
                IconButton(
                  onPressed: _showEditRatingDialog,
                  icon: const Icon(Icons.edit, color: kPrimaryColor),
                  tooltip: 'Edit Rating',
                ),
                // Delete button
                IconButton(
                  onPressed: _deleteMyRating,
                  icon: const Icon(Icons.delete_outline, color: kErrorColor),
                  tooltip: 'Delete Rating',
                ),
              ],
            ),
            if (_myRating!.comment != null && _myRating!.comment!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '"${_myRating!.comment}"',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kTextLightColor,
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ],
          ],
        ),
      );
    } else if (!_isEnrolled) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(kDefaultBorderRadius),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.orange),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Enroll in a course to rate this teacher',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.orange[700],
                    ),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildReviewStats(BuildContext context) {
    // Use stats from API, fallback to widget props or calculated values
    final avgRating = _avgRating > 0 ? _avgRating : (widget.avgRating ?? 0.0);
    final totalRatings = _totalRatings > 0 ? _totalRatings : (widget.totalRatings ?? _reviews.length);

    // Calculate rating distribution from reviews
    final distribution = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (var review in _reviews) {
      final rating = review.rating.clamp(1, 5);
      distribution[rating] = (distribution[rating] ?? 0) + 1;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kAccentColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        border: Border.all(color: kAccentColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          // Overall Rating
          Expanded(
            child: Column(
              children: [
                Text(
                  avgRating.toStringAsFixed(1),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: kAccentColor,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return Icon(
                      index < avgRating.floor()
                          ? Icons.star_rounded
                          : (index < avgRating ? Icons.star_half_rounded : Icons.star_border_rounded),
                      color: Colors.amber,
                      size: 20,
                    );
                  }),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalRatings Review${totalRatings == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: kTextLightColor,
                      ),
                ),
              ],
            ),
          ),

          // Divider
          Container(
            height: 60,
            width: 1,
            color: kTextLightColor.withValues(alpha: 0.3),
          ),

          // Rating Distribution
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRatingBar(context, 5, distribution[5] ?? 0, totalRatings),
                  _buildRatingBar(context, 4, distribution[4] ?? 0, totalRatings),
                  _buildRatingBar(context, 3, distribution[3] ?? 0, totalRatings),
                  _buildRatingBar(context, 2, distribution[2] ?? 0, totalRatings),
                  _buildRatingBar(context, 1, distribution[1] ?? 0, totalRatings),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingBar(BuildContext context, int stars, int count, int total) {
    final percentage = total > 0 ? count / total : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            '$stars',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kTextColor,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.star, size: 12, color: Colors.amber),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percentage,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(kAccentColor),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: kTextLightColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(BuildContext context, RatingModel review) {
    final initials = (review.studentName ?? 'User')
        .split(' ')
        .take(2)
        .map((e) => e.isNotEmpty ? e[0].toUpperCase() : '')
        .join();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reviewer Info
          Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: kPrimaryColor,
                backgroundImage: review.studentImage != null && review.studentImage!.isNotEmpty
                    ? NetworkImage(review.studentImage!)
                    : null,
                child: review.studentImage == null || review.studentImage!.isEmpty
                    ? Text(
                        initials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              // Name and Date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.studentName ?? 'Anonymous',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: kTextColor,
                          ),
                    ),
                    Text(
                      review.formattedDate,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kTextLightColor,
                          ),
                    ),
                  ],
                ),
              ),
              // Rating
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      review.rating.toString(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: kTextColor,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (review.comment != null && review.comment!.isNotEmpty) ...[
            const SizedBox(height: 12),
            // Review Comment
            Text(
              review.comment!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kTextLightColor,
                    height: 1.5,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bottom sheet for adding or editing a rating
class AddRatingBottomSheet extends StatefulWidget {
  final String teacherId;
  final RatingModel? existingRating; // For edit mode
  final VoidCallback onRatingSubmitted;

  const AddRatingBottomSheet({
    super.key,
    required this.teacherId,
    this.existingRating,
    required this.onRatingSubmitted,
  });

  @override
  State<AddRatingBottomSheet> createState() => _AddRatingBottomSheetState();
}

class _AddRatingBottomSheetState extends State<AddRatingBottomSheet> {
  final TextEditingController _commentController = TextEditingController();
  final RatingService _ratingService = RatingService();
  int _selectedRating = 0;
  bool _isSubmitting = false;

  bool get isEditMode => widget.existingRating != null;

  @override
  void initState() {
    super.initState();
    // Pre-fill if editing
    if (widget.existingRating != null) {
      _selectedRating = widget.existingRating!.rating;
      _commentController.text = widget.existingRating!.comment ?? '';
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitRating() async {
    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a rating'),
          backgroundColor: kErrorColor,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      if (isEditMode) {
        // Update existing rating
        await _ratingService.updateRating(
          token: authProvider.token!,
          ratingId: widget.existingRating!.id!,
          rating: _selectedRating,
          comment: _commentController.text.trim(),
        );
      } else {
        // Submit new rating
        await _ratingService.submitRating(
          token: authProvider.token!,
          teacherId: widget.teacherId,
          rating: _selectedRating,
          comment: _commentController.text.trim(),
        );
      }

      if (mounted) {
        Navigator.pop(context);
        widget.onRatingSubmitted();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditMode ? 'Rating updated successfully!' : 'Rating submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to ${isEditMode ? 'update' : 'submit'} rating: ${e.toString().replaceAll('Exception:', '').replaceAll('HttpException:', '')}'),
            backgroundColor: kErrorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                isEditMode ? 'Edit Your Rating' : 'Rate this Teacher',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isEditMode
                    ? 'Update your rating and review'
                    : 'Share your experience to help other students',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: kTextLightColor,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Star Rating
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starNumber = index + 1;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedRating = starNumber);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        _selectedRating >= starNumber
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 48,
                        color: _selectedRating >= starNumber
                            ? Colors.amber
                            : Colors.grey[400],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              Text(
                _getRatingText(),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: kPrimaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Comment Field
              TextField(
                controller: _commentController,
                maxLines: 4,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText: 'Write your review (optional)',
                  hintText: 'Share details about your experience with this teacher...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                    borderSide: const BorderSide(color: kPrimaryColor, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRating,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        isEditMode ? 'Update Rating' : 'Submit Rating',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
              const SizedBox(height: 16),

              // Cancel Button
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRatingText() {
    switch (_selectedRating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent!';
      default:
        return 'Tap to rate';
    }
  }
}

