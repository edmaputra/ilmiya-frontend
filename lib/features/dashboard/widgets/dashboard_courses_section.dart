import 'package:flutter/material.dart';
import 'package:kite_ui/kite_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../state/app_navigation_guard.dart';
import '../../../state/app_state.dart';
import '../data/dashboard_data_provider.dart';
import 'course_card.dart';

/// Courses section: a responsive grid of [CourseCard] plus the upcoming
/// submission alert. Reads only the provider's lesson list, never
/// `AppState.currentUser`.
class DashboardCoursesSection extends StatelessWidget {
  final DashboardDataProvider provider;
  final AppState state;

  const DashboardCoursesSection({
    super.key,
    required this.provider,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final c = KiteColors.of(context);
    final t = KiteText.of(context);
    final courses = provider.courses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.bookOpen,
                    size: 18, color: AppColors.forestSage),
                const SizedBox(width: KiteSpace.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: Text(
                    'Active Academic Courses',
                    overflow: TextOverflow.ellipsis,
                    style: t.h4,
                  ),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: () => state.setTab(AppNavigationGuard.gradesTab),
              icon: const Text(
                'Full Coursework & Grades',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.forestSage,
                ),
              ),
              label: const Icon(LucideIcons.arrowUpRight,
                  size: 14, color: AppColors.forestSage),
            ),
          ],
        ),
        const SizedBox(height: KiteSpace.md),
        if (courses.isEmpty)
          Container(
            padding: const EdgeInsets.all(KiteSpace.lg),
            decoration: BoxDecoration(
              color: c.background,
              borderRadius: KiteRadius.allLg,
              border: Border.all(color: c.border),
            ),
            child: Text(
              'No course data available for this session yet.',
              style: t.muted,
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final count = constraints.maxWidth > 550 ? 2 : 1;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: count,
                  crossAxisSpacing: KiteSpace.md,
                  mainAxisSpacing: KiteSpace.md,
                  childAspectRatio: count == 1 ? 2.3 : 1.7,
                ),
                itemCount: courses.length,
                itemBuilder: (context, index) {
                  return CourseCard(course: courses[index]);
                },
              );
            },
          ),
      ],
    );
  }
}
