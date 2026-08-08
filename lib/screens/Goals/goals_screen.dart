import 'package:flutter/material.dart';

import 'widgets/learning_header.dart';
import 'widgets/continue_course_card.dart';
import 'widgets/category_chip.dart';
import 'widgets/course_card.dart';
import 'widgets/certificate_card.dart';
import 'widgets/recommendation_card.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  final TextEditingController _searchController = TextEditingController();

  // ============================================================
  // CATEGORIES
  // ============================================================

  final List<String> categories = [
    'AWS',
    'Docker',
    'Linux',
    'Kubernetes',
    'Flutter',
    'Python',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      // ==========================================================
      // THEME-AWARE BACKGROUND
      // ==========================================================
      backgroundColor: theme.scaffoldBackgroundColor,

      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),

          slivers: [
            // ====================================================
            // HEADER
            // ====================================================
            const SliverToBoxAdapter(child: LearningHeader()),

            // ====================================================
            // SEARCH
            // ====================================================
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),

                child: TextField(
                  controller: _searchController,

                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),

                  decoration: InputDecoration(
                    // ------------------------------------------------
                    // HINT
                    // ------------------------------------------------
                    hintText: 'Search Courses',

                    hintStyle: TextStyle(
                      color: isDarkMode
                          ? Colors.grey.shade500
                          : Colors.grey.shade600,
                    ),

                    // ------------------------------------------------
                    // SEARCH ICON
                    // ------------------------------------------------
                    prefixIcon: Icon(
                      Icons.search_rounded,

                      color: isDarkMode
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),

                    // ------------------------------------------------
                    // BACKGROUND
                    // ------------------------------------------------
                    filled: true,

                    fillColor: theme.cardColor,

                    // ------------------------------------------------
                    // BORDER
                    // ------------------------------------------------
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),

                      borderSide: BorderSide.none,
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),

                      borderSide: BorderSide.none,
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),

                      borderSide: BorderSide(
                        color: isDarkMode
                            ? const Color(0xff8B6CFF)
                            : const Color(0xff2563EB),

                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),

            // ====================================================
            // CONTINUE LEARNING
            // ====================================================
            _sectionTitle(context, 'Continue Learning'),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            const SliverToBoxAdapter(child: ContinueCourseCard()),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),

            // ====================================================
            // CATEGORIES
            // ====================================================
            _sectionTitle(context, 'Categories'),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,

                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  scrollDirection: Axis.horizontal,

                  itemCount: categories.length,

                  separatorBuilder: (_, __) => const SizedBox(width: 12),

                  itemBuilder: (context, index) {
                    return CategoryChip(title: categories[index]);
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 30)),

            // ====================================================
            // MY COURSES
            // ====================================================
            _sectionTitle(context, 'My Courses'),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            const SliverToBoxAdapter(child: CourseCard()),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),

            // ====================================================
            // CERTIFICATES
            // ====================================================
            _sectionTitle(context, 'Certificates'),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            const SliverToBoxAdapter(child: CertificateCard()),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),

            // ====================================================
            // RECOMMENDED
            // ====================================================
            _sectionTitle(context, 'Recommended'),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            const SliverToBoxAdapter(child: RecommendationCard()),

            // Bottom spacing
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  SliverPadding _sectionTitle(BuildContext context, String title) {
    final ThemeData theme = Theme.of(context);

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),

      sliver: SliverToBoxAdapter(
        child: Text(
          title,

          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,

            color: theme.textTheme.titleLarge?.color,
          ),
        ),
      ),
    );
  }
}
