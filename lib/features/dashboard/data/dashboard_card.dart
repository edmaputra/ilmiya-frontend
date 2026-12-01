import 'package:flutter/widgets.dart';

import '../../../core/constants/app_permissions.dart';
import '../../../state/auth_notifier.dart';
import 'dashboard_data_provider.dart';

/// How far along a dashboard card is.
///
/// Implemented cards render real values from the data provider. Planned cards
/// render a dashed skeleton with no numbers and no student data; they are
/// permission-gated so a user can only see the skeleton of data they are meant
/// to eventually manage.
enum DashboardCardMaturity {
  /// Renders live data.
  implemented,

  /// Reserved for a domain that has no service yet.
  planned,
}

/// One tile on the dashboard.
///
/// The catalog ([DashboardCatalog]) is the single place that decides whether a
/// card is shown. Every gate resolves through [AuthNotifier], never through
/// `AppState.currentUser`, so the dashboard reflects the logged-in user.
class DashboardCardDefinition {
  const DashboardCardDefinition({
    required this.id,
    required this.title,
    required this.requiredPermissions,
    this.requiredRole,
    this.tenantWide = false,
    this.academicScope = false,
    required this.domain,
    this.maturity = DashboardCardMaturity.implemented,
    this.span,
    required this.builder,
  });

  /// Stable identifier, also used as a test handle and for feature flags.
  final String id;

  final String title;

  /// At least one of these grants the card. Empty means "any authenticated
  /// user" (the context header and the attention feed).
  final List<String> requiredPermissions;

  /// Optional single-role allowlist, checked with [AuthNotifier.hasRole].
  final String? requiredRole;

  /// Aggregate over the whole tenant; only shown to tenant-wide admins
  /// (superadmin or tenant admin).
  final bool tenantWide;

  /// Optional: additionally require the user to be inside the [academicScope]
  /// boundary.
  final bool academicScope;

  final DashboardCardMaturity maturity;

  /// Column span in the responsive grid.
  final int? span;

  /// Domain bucket, used for grouping and tests.
  final String domain;

  final Widget Function(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) builder;
}

/// Domain groups used by catalog tests and by the card's maturity badge.
class DashboardCardDomain {
  const DashboardCardDomain._();

  static const String identity = 'identity';
  static const String attention = 'attention';
  static const String institution = 'institution';
  static const String iam = 'iam';
  static const String academics = 'academics';
  static const String tenant = 'tenant';
  static const String platform = 'platform';
  static const String attendance = 'attendance';
  static const String examinations = 'examinations';
  static const String finance = 'finance';
  static const String hr = 'hr';
  static const String audit = 'audit';
}

/// Permission sets the catalog references, kept close to [AppPermissions] so a
/// domain rename never leaves a raw permission string behind.
class DashboardCardPermissions {
  const DashboardCardPermissions._();

  static const List<String> attention = <String>[];

  static const List<String> institutionProfile =
      AppPermissions.schoolProfileView;
  static const List<String> schools = AppPermissions.schoolsCampusesView;
  static const List<String> academicYears = AppPermissions.academicYearsView;

  static const List<String> iam = AppPermissions.iamView;
  static const List<String> passwordPolicy =
      AppPermissions.iamPasswordPolicyTabView;

  static const List<String> grades = AppPermissions.coursesAndGradesView;

  static const List<String> tenant = [
    AppPermissions.tenantRead,
    AppPermissions.tenantWrite
  ];

  static const List<String> platform = <String>[]; // gated by session kind

  /// A student-only set: course and profile reads, which every learner holds.
  static const List<String> learning = [
    AppPermissions.academicCourseRead,
    AppPermissions.studentProfileRead,
    AppPermissions.attendanceRecordRead,
  ];

  static const List<String> examinations = AppPermissions.examReportCardsView;

  static const List<String> finance = AppPermissions.financeView;
  static const List<String> hr = AppPermissions.hrView;

  /// Audit access is not a domain a learner is granted; it stays explicit so
  /// the card is never shown by accident through the wildcard-free list.
  static const List<String> auditLog = [AppPermissions.auditLogRead];
}
