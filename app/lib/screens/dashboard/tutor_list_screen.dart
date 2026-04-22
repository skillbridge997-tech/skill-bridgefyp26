import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/models/user_model.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/screens/tutor_profile/tutor_profile_screen.dart';
import 'package:student_tutor_app/services/api_service.dart';
import 'package:student_tutor_app/services/authenticated_api_service.dart';
import 'package:student_tutor_app/services/teacher_search_service.dart';
import 'package:student_tutor_app/utils/constants.dart';

class TutorListScreen extends StatefulWidget {
  final String searchQuery;

  const TutorListScreen({super.key, required this.searchQuery});

  @override
  State<TutorListScreen> createState() => _TutorListScreenState();
}

class _TutorListScreenState extends State<TutorListScreen> {
  late TextEditingController _searchController;
  List<UserModel> _teachers = [];
  // Sorting options
  SortOption _selectedSort = SortOption.rating;
  // Pagination
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  bool _hasMore = true; // whether server may have more pages
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';
  int _currentPage = 1;
  int _totalTeachers = 0;
  final int _limit = 10;

  late TeacherSearchService _teacherSearchService;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);

    // Listen for text changes to update search button state
    _searchController.addListener(() {
      setState(() {}); // Rebuild to update button enabled/disabled state
    });

    // Initialize search service
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final apiService = ApiService();
    final authenticatedApi = AuthenticatedApiService(apiService, authProvider);
    _teacherSearchService = TeacherSearchService(authenticatedApi);

    // Only search if there's an initial query, otherwise show search prompt
    if (widget.searchQuery.isNotEmpty) {
      _searchTeachers();
    }

    // Pagination: listen for scroll to bottom
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        _loadMoreTeachers();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.removeListener(() {});
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _searchTeachers() async {
    // Initial search (page 1): reset pagination
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
      _currentPage = 1;
      _hasMore = true;
    });

    try {
      // Search with city area from query
      final result = await _teacherSearchService.searchTeachers(
        cityArea: widget.searchQuery.isNotEmpty ? widget.searchQuery : null,
        page: _currentPage,
        limit: _limit,
      );

      // Apply sorting to fetched list
      final fetched = (result['teachers'] as List<UserModel>).toList();
      _applySortToList(fetched);

      setState(() {
        _teachers = fetched;
        _totalTeachers = result['total'] as int;
        _isLoading = false;
        // if fetched less than limit then no more pages
        if (fetched.length < _limit || _teachers.length >= (_totalTeachers)) {
          _hasMore = false;
        }
      });

      print('✅ Loaded ${_teachers.length} teachers');
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = e.toString();
      });
      print('❌ Error loading teachers: $e');
    }
  }

  Future<void> _filterTutors(String query) async {
    // Search teachers from API with new query
    // reset pagination on new filter
    setState(() {
      _isLoading = true;
      _hasError = false;
      _currentPage = 1;
      _hasMore = true;
    });

    try {
      final result = await _teacherSearchService.searchTeachers(
        cityArea: query.isNotEmpty ? query : null,
        page: 1,
        limit: _limit,
      );

      final fetched = (result['teachers'] as List<UserModel>).toList();
      _applySortToList(fetched);

      setState(() {
        _teachers = fetched;
        _totalTeachers = result['total'] as int;
        _currentPage = 1;
        _isLoading = false;
        if (fetched.length < _limit || _teachers.length >= (_totalTeachers)) {
          _hasMore = false;
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _loadMoreTeachers() async {
    if (_isLoadingMore || !_hasMore) return; // prevent duplicate loads or if no more data

    setState(() {
      _isLoadingMore = true;
    });

    try {
      // Load next page of teachers
      final result = await _teacherSearchService.searchTeachers(
        cityArea: widget.searchQuery.isNotEmpty ? widget.searchQuery : null,
        page: _currentPage + 1,
        limit: _limit,
      );

      final fetched = (result['teachers'] as List<UserModel>).toList();
      _applySortToList(fetched);

      setState(() {
        _teachers.addAll(fetched);
        _totalTeachers = result['total'] as int;
        _currentPage++;
        _isLoadingMore = false;
        // if fetched less than limit then no more pages
        if (fetched.length < _limit || _teachers.length >= (_totalTeachers)) {
          _hasMore = false;
        }
      });

      print('✅ Loaded more teachers, total: ${_teachers.length}');
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
        _hasError = true;
        _errorMessage = e.toString();
      });
      print('❌ Error loading more teachers: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kTextColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          autofocus: false,
          decoration: InputDecoration(
            hintText: 'Search by city area...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: kTextLightColor),
          ),
          style: TextStyle(color: kTextColor, fontSize: 16),
          onSubmitted: _filterTutors,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, color: kTextColor),
              onPressed: () {
                _searchController.clear();
                setState(() {}); // Refresh to update button states
                _filterTutors('');
              },
            ),
          IconButton(
            icon: Icon(
              Icons.search,
              color: _searchController.text.isNotEmpty ? kPrimaryColor : kTextLightColor,
            ),
            onPressed: _searchController.text.isNotEmpty
                ? () {
                    _filterTutors(_searchController.text);
                  }
                : null,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Results Header
          Container(
            padding: const EdgeInsets.all(kDefaultPadding),
            color: Colors.white,
            child: Row(
              children: [
                Text(
                  _isLoading
                      ? 'Searching...'
                      : _teachers.isEmpty && widget.searchQuery.isEmpty && _searchController.text.isEmpty
                          ? 'Ready to Search'
                          : '$_totalTeachers Teacher${_totalTeachers == 1 ? '' : 's'} Found',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: kTextColor,
                      ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.filter_list, color: kPrimaryColor),
                  onPressed: () {
                    // Use bottom sheet to present sorting options (integrated into existing filter button)
                    showModalBottomSheet<void>(
                      context: context,
                      builder: (BuildContext ctx) {
                        return SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ListTile(
                                leading: const Icon(Icons.star, color: Colors.amber),
                                title: Text(SortOption.rating.displayName),
                                trailing: _selectedSort == SortOption.rating ? const Icon(Icons.check, color: kPrimaryColor) : null,
                                onTap: () {
                                  Navigator.pop(ctx);
                                  setState(() {
                                    _selectedSort = SortOption.rating;
                                    _applySortToList(_teachers);
                                  });
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.attach_money, color: Colors.green),
                                title: Text(SortOption.price.displayName),
                                trailing: _selectedSort == SortOption.price ? const Icon(Icons.check, color: kPrimaryColor) : null,
                                onTap: () {
                                  Navigator.pop(ctx);
                                  setState(() {
                                    _selectedSort = SortOption.price;
                                    _applySortToList(_teachers);
                                  });
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.fiber_new, color: kPrimaryColor),
                                title: Text(SortOption.newest.displayName),
                                trailing: _selectedSort == SortOption.newest ? const Icon(Icons.check, color: kPrimaryColor) : null,
                                onTap: () {
                                  Navigator.pop(ctx);
                                  setState(() {
                                    _selectedSort = SortOption.newest;
                                    _applySortToList(_teachers);
                                  });
                                },
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),

          // Teachers List
          Expanded(
            child: _isLoading
                ? _buildLoadingState()
                : _hasError
                    ? _buildErrorState()
                    : _teachers.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(kDefaultPadding),
                            itemCount: _teachers.length + (_isLoadingMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index >= _teachers.length) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator())),
                                );
                              }
                              return _buildTutorCard(context, _teachers[index]);
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Searching for teachers...'),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: kErrorColor),
          const SizedBox(height: 16),
          Text(
            'Failed to load teachers',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              _errorMessage.contains('HttpException')
                  ? 'Cannot connect to server. Please check your internet connection.'
                  : _errorMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kTextLightColor,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _searchTeachers,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    // Check if user has searched yet
    final hasSearched = _searchController.text.isNotEmpty || widget.searchQuery.isNotEmpty;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasSearched ? Icons.search_off : Icons.search,
            size: 80,
            color: hasSearched
                ? kTextLightColor.withValues(alpha: 0.5)
                : kPrimaryColor.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            hasSearched ? 'No teachers found' : 'Search for Teachers',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            hasSearched
                ? 'Try searching with different city area'
                : 'Enter a city or area name to find teachers',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: kTextLightColor,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTutorCard(BuildContext context, UserModel teacher) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TutorProfileScreen(tutor: teacher),
            ),
          );
        },
        borderRadius: BorderRadius.circular(kDefaultBorderRadius),
        child: Padding(
          padding: const EdgeInsets.all(kDefaultPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture
              CircleAvatar(
                radius: 35,
                backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
                child: teacher.profilePicUrl != null && teacher.profilePicUrl!.isNotEmpty
                    ? ClipOval(
                        child: Image.network(
                          teacher.profilePicUrl!,
                          width: 70,
                          height: 70,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _getInitialsAvatar(teacher.name);
                          },
                        ),
                      )
                    : _getInitialsAvatar(teacher.name),
              ),
              const SizedBox(width: 12),

              // Tutor Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      teacher.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: kTextColor,
                          ),
                    ),
                    const SizedBox(height: 4),

                    // Qualification
                    if (teacher.qualification != null)
                      Text(
                        teacher.qualification!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: kTextLightColor,
                            ),
                      ),
                    const SizedBox(height: 4),

                    // Rating (avgRating) display
                    if (teacher.avgRating != null) ...[
                      Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: Colors.amber),
                          const SizedBox(width: 6),
                          Text(
                            (teacher.avgRating ?? 0.0).toStringAsFixed(1),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: kTextColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(width: 6),
                          if (teacher.totalRatings != null)
                            Text(
                              '(${teacher.totalRatings} review${(teacher.totalRatings ?? 0) == 1 ? '' : 's'})',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: kTextLightColor,
                                  ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                    ] else ...[
                      const SizedBox(height: 6),
                    ],

                    // Subjects
                    if (teacher.subjects != null && teacher.subjects!.isNotEmpty)
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: teacher.subjects!.take(3).map((subject) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: kPrimaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              subject,
                              style: TextStyle(
                                fontSize: 11,
                                color: kPrimaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 8),

                    // Location and Hourly Rate
                    Row(
                      children: [
                        if (teacher.address != null)
                          Expanded(
                            child: Row(
                              children: [
                                Icon(Icons.location_on, size: 14, color: kTextLightColor),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    teacher.address!,
                                    style: TextStyle(fontSize: 12, color: kTextLightColor),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (teacher.hourlyRate != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            'Rs. ${teacher.hourlyRate}/hr',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: kAccentColor,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Arrow Icon
              const Icon(Icons.arrow_forward_ios, size: 16, color: kTextLightColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getInitialsAvatar(String name) {
    final nameParts = name.split(' ');
    final initials = nameParts.length >= 2
        ? '${nameParts[0][0]}${nameParts[1][0]}'
        : name.isNotEmpty
            ? name[0]
            : '?';
    return Text(
      initials.toUpperCase(),
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: kPrimaryColor,
      ),
    );
  }

  // Apply currently selected sort to given list (in-place)
  void _applySortToList(List<UserModel> list) {
    switch (_selectedSort) {
      case SortOption.rating:
        list.sort((a, b) => (b.avgRating ?? 0.0).compareTo(a.avgRating ?? 0.0));
        break;
      case SortOption.price:
        int _parsePrice(String? p) {
          if (p == null) return 0;
          // remove non-digits
          final digits = p.replaceAll(RegExp(r'[^0-9]'), '');
          return int.tryParse(digits) ?? 0;
        }

        list.sort((a, b) => _parsePrice(a.hourlyRate).compareTo(_parsePrice(b.hourlyRate)));
        break;
      case SortOption.newest:
        // If backend provides createdAt on user, parse and sort; otherwise fallback to id ordering (lexicographic desc)
        list.sort((a, b) {
          // try createdAt if available in toJson map
          DateTime? da;
          DateTime? db;
          try {
            final ma = a.toJson();
            final mb = b.toJson();
            if (ma['createdAt'] != null) da = DateTime.tryParse(ma['createdAt'].toString());
            if (mb['createdAt'] != null) db = DateTime.tryParse(mb['createdAt'].toString());
          } catch (_) {}
          if (da != null && db != null) return db.compareTo(da);
          // ids are non-nullable strings on UserModel, compare lexicographically as fallback
          return b.id.compareTo(a.id);
        });
        break;
    }
  }
}

// Sorting enum helper
enum SortOption { rating, price, newest }

extension SortOptionExt on SortOption {
  String get displayName {
    switch (this) {
      case SortOption.rating:
        return 'Rating';
      case SortOption.price:
        return 'Price';
      case SortOption.newest:
        return 'Newest';
    }
  }
}
