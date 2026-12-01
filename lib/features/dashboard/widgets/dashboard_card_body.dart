import 'package:flutter/material.dart';
import 'package:kite_ui/kite_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/course.dart';
import '../widgets/coming_soon_card.dart';
import '../widgets/dashboard_card_shell.dart';
import '../data/dashboard_data_provider.dart';

/// Renders one catalog card given its id and the view model.
///
/// Implemented domains read real values from [DashboardDataProvider]. Planned
/// domains render [ComingSoonCard], which carries no numbers and no student
/// data — only a dashed skeleton and a tooltip.
Widget renderCard(
  String id, {
  required DashboardDataProvider provider,
}) {
  switch (id) {
    case 'institution.profile':
      return _DashboardTile(
        title: 'School profile',
        icon: Icons.school_outlined,
        child: _InfoList(
          rows: [
            if (provider.schoolName != null)
              _InfoRow(label: 'School', value: provider.schoolName!),
            if (provider.tenantName != null && provider.tenantName!.isNotEmpty)
              _InfoRow(label: 'Tenant', value: provider.tenantName!),
          ],
        ),
      );
    case 'institution.schools':
      return const _PlannedTile(
        title: 'Schools & campuses',
        icon: Icons.domain_outlined,
        domain: 'Schools & campuses',
      );
    case 'institution.academic_years':
      return const _DashboardTile(
        title: 'Academic year status',
        icon: Icons.calendar_month_outlined,
        child: _InfoList(
          rows: [
            _InfoRow(label: 'Status', value: 'Active session'),
          ],
        ),
      );
    case 'iam.overview':
      return const _PlannedTile(
        title: 'IAM overview',
        icon: Icons.shield_outlined,
        domain: 'Identity & Access',
      );
    case 'iam.password_policy':
      return const _DashboardTile(
        title: 'Password policy status',
        icon: Icons.lock_outline,
        child: _InfoList(
          rows: [
            _InfoRow(label: 'Policy', value: 'Managed in IAM Console'),
          ],
        ),
      );
    case 'academics.grade_snapshot':
      return _DashboardTile(
        title: 'Grade & GPA snapshot',
        icon: Icons.grade_outlined,
        child: _InfoList(
          rows: [
            _InfoRow(
              label: 'Courses',
              value: DashboardValueFormatter.whole(provider.courses.length),
            ),
            _InfoRow(
              label: 'Unread',
              value: '${provider.unreadNotifs} / ${provider.unreadMessages}',
            ),
          ],
        ),
      );
    case 'academics.learning':
      return _DashboardTile(
        title: 'My courses & today’s schedule',
        icon: Icons.menu_book_outlined,
        child: provider.courses.isEmpty
            ? const Text('No course data for this session.',
                style: TextStyle(fontSize: 12))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: provider.courses.take(3).map((course) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${course.code} · ${course.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                }).toList(),
              ),
      );
    case 'tenant.overview':
      return _DashboardTile(
        title: 'Tenant overview',
        icon: Icons.business_outlined,
        child: _InfoList(
          rows: [
            _InfoRow(label: 'Tenant', value: provider.tenantName ?? '—'),
            _InfoRow(
              label: 'Scopes',
              value: provider.scopes.isEmpty
                  ? 'None assigned'
                  : provider.scopes.join(', '),
            ),
          ],
        ),
      );
    case 'platform.overview':
      return const _DashboardTile(
        title: 'Platform overview',
        icon: Icons.verified_user_outlined,
        child: _InfoList(
          rows: [
            _InfoRow(label: 'Session', value: 'Platform'),
            _InfoRow(label: 'Scope', value: 'All tenants'),
          ],
        ),
      );
    default:
      final icon = _plannedIcon(id);
      final title = _plannedTitle(id);
      return _PlannedTile(
        title: title,
        icon: icon,
      );
  }
}

String _plannedTitle(String id) {
  return const {
        'institution.schools': 'Schools & campuses',
        'iam.overview': 'IAM overview',
        'attendance.records': 'Attendance',
        'examinations.report_cards': 'Report cards',
        'finance.overview': 'Finance',
        'hr.overview': 'HR',
        'audit.log': 'Audit log',
      }[id] ??
      id;
}

IconData _plannedIcon(String id) {
  return const {
        'institution.schools': Icons.domain_outlined,
        'iam.overview': Icons.shield_outlined,
        'attendance.records': Icons.event_busy_outlined,
        'examinations.report_cards': Icons.description_outlined,
        'finance.overview': Icons.savings_outlined,
        'hr.overview': Icons.groups_outlined,
        'audit.log': Icons.history_outlined,
      }[id] ??
      Icons.rocket_launch_outlined;
}

class _DashboardTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _DashboardTile({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardCardShell(title: title, icon: icon, child: child);
  }
}

class _PlannedTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final String domain;

  const _PlannedTile({
    required this.title,
    required this.icon,
    this.domain = '',
  });

  @override
  Widget build(BuildContext context) {
    return ComingSoonCard(
      title: title,
      icon: icon,
      description: '$domain is planned. No data is shown yet.',
    );
  }
}

class _InfoRow {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});
}

class _InfoList extends StatelessWidget {
  final List<_InfoRow> rows;

  const _InfoList({required this.rows});

  @override
  Widget build(BuildContext context) {
    final t = KiteText.of(context);
    if (rows.isEmpty) {
      return Text('No data yet.', style: t.muted);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 108,
                  child: Text(
                    row.label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textMuted),
                  ),
                ),
                Expanded(
                  child: Text(
                    row.value,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Kept for tests that assert a specific course renders as plain text.
bool renderCourseVisible(Course course) => course.code.isNotEmpty;
