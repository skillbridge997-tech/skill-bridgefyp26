import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:student_tutor_app/providers/auth_provider.dart';
import 'package:student_tutor_app/providers/parent_provider.dart';
import 'package:student_tutor_app/utils/constants.dart';
import 'package:student_tutor_app/widgets/custom_button.dart';

class ParentHomeTab extends StatefulWidget {
  const ParentHomeTab({super.key});

  @override
  State<ParentHomeTab> createState() => _ParentHomeTabState();
}

class _ParentHomeTabState extends State<ParentHomeTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ParentProvider>().fetchDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final parentName = context.select<AuthProvider, String>((p) => p.user?.name ?? 'Parent');
    
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<ParentProvider>().fetchDashboardData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(kDefaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(parentName),
                const SizedBox(height: kDefaultPadding * 1.5),
                
                Text(
                  'My Children',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: kTextColor,
                  ),
                ),
                const SizedBox(height: kDefaultPadding),
                
                Consumer<ParentProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    
                    if (provider.errorMessage != null) {
                      return Center(
                        child: Column(
                          children: [
                            Text('Error: ${provider.errorMessage}', style: const TextStyle(color: kErrorColor)),
                            const SizedBox(height: 10),
                            CustomButton(
                              text: 'Retry',
                              onPressed: () => provider.fetchDashboardData(),
                            ),
                          ],
                        ),
                      );
                    }
                    
                    final children = provider.children;
                    if (children.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Text('No children linked to your account yet.'),
                        ),
                      );
                    }
                    
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: children.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final child = children[index];
                        return _buildChildCard(context, child);
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String name) {
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: kPrimaryColor.withValues(alpha: 0.1),
          child: const Icon(Icons.family_restroom_rounded, color: kPrimaryColor, size: 30),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, $name',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Parent Dashboard',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: kTextLightColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChildCard(BuildContext context, dynamic childData) {
    final String name = childData['fullName'] ?? 'Unknown Child';
    final String email = childData['email'] ?? '';
    final String? image = childData['image'];
    final List enrollments = childData['enrollments'] ?? [];

    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: image != null && image.isNotEmpty ? NetworkImage(image) : null,
                  child: image == null || image.isEmpty ? const Icon(Icons.person) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      Text(
                        email,
                        style: TextStyle(color: kTextLightColor, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${enrollments.length} Courses',
                    style: const TextStyle(color: kPrimaryColor, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            const Text(
              'Enrolled Courses:',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 8),
            if (enrollments.isEmpty)
              const Text('Not enrolled in any courses yet.', style: TextStyle(fontStyle: FontStyle.italic, color: kTextLightColor, fontSize: 13))
            else
              ...enrollments.map((enrollment) {
                final course = enrollment['course'];
                if (course == null) return const SizedBox.shrink();
                final teacher = course['teacher'];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.book_outlined, color: kPrimaryColor, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              course['courseName'] ?? 'Unnamed Course',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            if (teacher != null)
                              Text(
                                'Tutor: ${teacher['fullName']}',
                                style: TextStyle(color: kTextLightColor, fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        'Enrolled: ${_formatDate(enrollment['enrolledAt'])}',
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }
}
