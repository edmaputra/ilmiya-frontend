import 'package:flutter/widgets.dart';

import '../../../core/constants/app_permissions.dart';
import '../../../state/auth_notifier.dart';
import 'dashboard_card.dart';
import 'dashboard_data_provider.dart';
import '../widgets/dashboard_card_body.dart';

/// The ordered dashboard catalog.
///
/// [visibleFor] is the **only** dashboard visibility decision point. A card is
/// visible when the user holds at least one permission in its set (or an
/// allowlisted role) and the card's scope matches the session. No screen and no
/// card body calls `hasPermission` itself.
class DashboardCatalog {
  const DashboardCatalog._();

  /// Grant card if the user has any of these; empty means "any authenticated
  /// user" (context header, attention feed, platform overview).
  static const List<String> _gatesAttention = <String>[];

  static const List<DashboardCardDefinition> _all = [
    DashboardCardDefinition(
      id: 'context.header',
      title: 'Your context',
      requiredPermissions: <String>[],
      domain: DashboardCardDomain.identity,
      maturity: DashboardCardMaturity.implemented,
      span: 4,
      builder: _contextHeader,
    ),
    DashboardCardDefinition(
      id: 'attention.needs_you',
      title: 'Needs your attention',
      requiredPermissions: _gatesAttention,
      domain: DashboardCardDomain.attention,
      maturity: DashboardCardMaturity.implemented,
      span: 4,
      builder: _attention,
    ),
    DashboardCardDefinition(
      id: 'institution.profile',
      title: 'School profile',
      requiredPermissions: DashboardCardPermissions.institutionProfile,
      domain: DashboardCardDomain.institution,
      maturity: DashboardCardMaturity.implemented,
      builder: _schoolProfile,
    ),
    DashboardCardDefinition(
      id: 'institution.schools',
      title: 'Schools & campuses',
      requiredPermissions: DashboardCardPermissions.schools,
      domain: DashboardCardDomain.institution,
      maturity: DashboardCardMaturity.implemented,
      builder: _schools,
    ),
    DashboardCardDefinition(
      id: 'institution.academic_years',
      title: 'Academic year status',
      requiredPermissions: DashboardCardPermissions.academicYears,
      domain: DashboardCardDomain.institution,
      maturity: DashboardCardMaturity.implemented,
      builder: _academicYears,
    ),
    DashboardCardDefinition(
      id: 'iam.overview',
      title: 'IAM overview',
      requiredPermissions: DashboardCardPermissions.iam,
      requiredRole: 'TENANT_ADMIN',
      domain: DashboardCardDomain.iam,
      maturity: DashboardCardMaturity.implemented,
      builder: _iamOverview,
    ),
    DashboardCardDefinition(
      id: 'iam.password_policy',
      title: 'Password policy status',
      requiredPermissions: DashboardCardPermissions.passwordPolicy,
      domain: DashboardCardDomain.iam,
      maturity: DashboardCardMaturity.implemented,
      builder: _passwordPolicy,
    ),
    DashboardCardDefinition(
      id: 'academics.grade_snapshot',
      title: 'Grade & GPA snapshot',
      requiredPermissions: DashboardCardPermissions.grades,
      academicScope: true,
      domain: DashboardCardDomain.academics,
      maturity: DashboardCardMaturity.implemented,
      builder: _gradeSnapshot,
    ),
    DashboardCardDefinition(
      id: 'academics.learning',
      title: 'My courses & today’s schedule',
      requiredPermissions: DashboardCardPermissions.learning,
      academicScope: true,
      domain: DashboardCardDomain.academics,
      maturity: DashboardCardMaturity.implemented,
      builder: _learning,
    ),
    DashboardCardDefinition(
      id: 'tenant.overview',
      title: 'Tenant overview',
      requiredPermissions: DashboardCardPermissions.tenant,
      tenantWide: true,
      domain: DashboardCardDomain.tenant,
      maturity: DashboardCardMaturity.implemented,
      builder: _tenantOverview,
    ),
    DashboardCardDefinition(
      id: 'platform.overview',
      title: 'Platform overview',
      requiredPermissions: <String>[],
      domain: DashboardCardDomain.platform,
      maturity: DashboardCardMaturity.implemented,
      builder: _platformOverview,
    ),
    DashboardCardDefinition(
      id: 'attendance.records',
      title: 'Attendance',
      requiredPermissions: [AppPermissions.attendanceRecordRead],
      domain: DashboardCardDomain.attendance,
      maturity: DashboardCardMaturity.planned,
      builder: _attendance,
    ),
    DashboardCardDefinition(
      id: 'examinations.report_cards',
      title: 'Report cards',
      requiredPermissions: DashboardCardPermissions.examinations,
      domain: DashboardCardDomain.examinations,
      maturity: DashboardCardMaturity.planned,
      builder: _reportCards,
    ),
    DashboardCardDefinition(
      id: 'finance.overview',
      title: 'Finance',
      requiredPermissions: DashboardCardPermissions.finance,
      domain: DashboardCardDomain.finance,
      maturity: DashboardCardMaturity.planned,
      builder: _finance,
    ),
    DashboardCardDefinition(
      id: 'hr.overview',
      title: 'HR',
      requiredPermissions: DashboardCardPermissions.hr,
      domain: DashboardCardDomain.hr,
      maturity: DashboardCardMaturity.planned,
      builder: _hr,
    ),
    DashboardCardDefinition(
      id: 'audit.log',
      title: 'Audit log',
      requiredPermissions: DashboardCardPermissions.auditLog,
      domain: DashboardCardDomain.audit,
      maturity: DashboardCardMaturity.planned,
      builder: _auditLog,
    ),
  ];

  /// Cards visible to [auth], in catalog order.
  static List<DashboardCardDefinition> visibleFor(AuthNotifier auth) {
    return _all.where((card) => _isVisible(auth, card)).toList(growable: false);
  }

  static bool isVisible(AuthNotifier auth, DashboardCardDefinition card) =>
      _isVisible(auth, card);

  static bool _isVisible(AuthNotifier auth, DashboardCardDefinition card) {
    if (!auth.isAuthenticated) return false;

    // Platform sessions see the platform card set only. They hold `*`
    // permissions, so the domain rules below would otherwise leak every
    // institution, academic, and finance card into a school-less session.
    if (card.domain == DashboardCardDomain.platform) {
      return auth.isPlatformSession;
    }
    if (auth.isPlatformSession) return false;

    if (card.requiredRole != null && !auth.hasRole(card.requiredRole!)) {
      return false;
    }

    if (card.tenantWide) {
      return auth.isTenantWideAdmin &&
          auth.hasAnyPermission(card.requiredPermissions);
    }

    if (card.requiredPermissions.isEmpty) return true;

    if (!auth.hasAnyPermission(card.requiredPermissions)) return false;

    if (card.academicScope && !auth.canAccessScopePath('/CAMPUS_MAIN')) {
      return false;
    }

    return true;
  }

  static List<DashboardCardDefinition> planned() => _all
      .where((card) => card.maturity == DashboardCardMaturity.planned)
      .toList(growable: false);

  static List<DashboardCardDefinition> get all =>
      List<DashboardCardDefinition>.unmodifiable(_all);

  static bool containsId(String id) => _all.any((card) => card.id == id);

  // Each body resolves to the renderer in dashboard_card_body.dart. onOpenScope
  // is null here because these bodies are pure; the screen wires navigation
  // through the tile's "Open" action where a tab is meaningful.

  static Widget _contextHeader(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'context.header',
        provider: provider,
      );

  static Widget _attention(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'attention.needs_you',
        provider: provider,
      );

  static Widget _schoolProfile(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'institution.profile',
        provider: provider,
      );

  static Widget _schools(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'institution.schools',
        provider: provider,
      );

  static Widget _academicYears(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'institution.academic_years',
        provider: provider,
      );

  static Widget _iamOverview(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'iam.overview',
        provider: provider,
      );

  static Widget _passwordPolicy(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'iam.password_policy',
        provider: provider,
      );

  static Widget _gradeSnapshot(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'academics.grade_snapshot',
        provider: provider,
      );

  static Widget _learning(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'academics.learning',
        provider: provider,
      );

  static Widget _tenantOverview(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'tenant.overview',
        provider: provider,
      );

  static Widget _platformOverview(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'platform.overview',
        provider: provider,
      );

  static Widget _attendance(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'attendance.records',
        provider: provider,
      );

  static Widget _reportCards(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'examinations.report_cards',
        provider: provider,
      );

  static Widget _finance(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'finance.overview',
        provider: provider,
      );

  static Widget _hr(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'hr.overview',
        provider: provider,
      );

  static Widget _auditLog(
    BuildContext context,
    DashboardDataProvider provider,
    AuthNotifier auth,
  ) =>
      renderCard(
        'audit.log',
        provider: provider,
      );
}
