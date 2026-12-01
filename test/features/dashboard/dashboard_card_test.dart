import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilmiya_app/core/constants/app_permissions.dart';
import 'package:ilmiya_app/features/dashboard/data/dashboard_card.dart';

void main() {
  group('DashboardCardMaturity', () {
    test('has exactly two values', () {
      expect(DashboardCardMaturity.values, hasLength(2));
      expect(DashboardCardMaturity.values.map((v) => v.name).toSet(), {
        'implemented',
        'planned',
      });
    });
  });

  group('DashboardCardDomain', () {
    test('exposes twelve lowercase underscore-separated buckets', () {
      final values = <String>{
        DashboardCardDomain.identity,
        DashboardCardDomain.attention,
        DashboardCardDomain.institution,
        DashboardCardDomain.iam,
        DashboardCardDomain.academics,
        DashboardCardDomain.tenant,
        DashboardCardDomain.platform,
        DashboardCardDomain.attendance,
        DashboardCardDomain.examinations,
        DashboardCardDomain.finance,
        DashboardCardDomain.hr,
        DashboardCardDomain.audit,
      };
      expect(values, hasLength(12));
      for (final value in values) {
        expect(RegExp(r'^[a-z_]+$').hasMatch(value), isTrue,
            reason:
                'bucket "$value" must be lowercase and underscore-separated');
      }
    });
  });

  group('DashboardCardPermissions', () {
    test('attention and platform are intentionally empty', () {
      expect(DashboardCardPermissions.attention, isEmpty);
      expect(DashboardCardPermissions.platform, isEmpty);
    });

    test('catalog aliases resolve to the catalog constants', () {
      expect(DashboardCardPermissions.institutionProfile,
          same(AppPermissions.schoolProfileView));
      expect(DashboardCardPermissions.schools,
          same(AppPermissions.schoolsCampusesView));
      expect(DashboardCardPermissions.academicYears,
          same(AppPermissions.academicYearsView));
      expect(DashboardCardPermissions.iam, same(AppPermissions.iamView));
      expect(DashboardCardPermissions.passwordPolicy,
          same(AppPermissions.iamPasswordPolicyTabView));
      expect(DashboardCardPermissions.grades,
          same(AppPermissions.coursesAndGradesView));
      expect(DashboardCardPermissions.examinations,
          same(AppPermissions.examReportCardsView));
      expect(
          DashboardCardPermissions.finance, same(AppPermissions.financeView));
      expect(DashboardCardPermissions.hr, same(AppPermissions.hrView));
    });

    test('tenant and learning sets include the required codes', () {
      expect(
          DashboardCardPermissions.tenant,
          containsAll([
            AppPermissions.tenantRead,
            AppPermissions.tenantWrite,
          ]));
      expect(
          DashboardCardPermissions.learning,
          containsAll([
            AppPermissions.academicCourseRead,
            AppPermissions.studentProfileRead,
            AppPermissions.attendanceRecordRead,
          ]));
    });

    test('auditLog is explicit and single-code', () {
      expect(DashboardCardPermissions.auditLog,
          contains(AppPermissions.auditLogRead));
      expect(DashboardCardPermissions.auditLog, hasLength(1));
    });
  });

  group('DashboardCardDefinition', () {
    Widget builder() => const SizedBox.shrink();

    test('defaults to implemented maturity with no tenant-wide scope', () {
      final definition = DashboardCardDefinition(
        id: 'test.card',
        title: 'Test card',
        requiredPermissions: const [],
        domain: DashboardCardDomain.identity,
        builder: (_, __, ___) => builder(),
      );

      expect(definition.id, 'test.card');
      expect(definition.title, 'Test card');
      expect(definition.requiredPermissions, isEmpty);
      expect(definition.requiredRole, isNull);
      expect(definition.tenantWide, isFalse);
      expect(definition.academicScope, isFalse);
      expect(definition.domain, DashboardCardDomain.identity);
      expect(definition.maturity, DashboardCardMaturity.implemented);
      expect(definition.span, isNull);
    });

    test('requiredRole and flags are preserved when set', () {
      final definition = DashboardCardDefinition(
        id: 'test.iam',
        title: 'IAM card',
        requiredPermissions: DashboardCardPermissions.iam,
        requiredRole: 'TENANT_ADMIN',
        tenantWide: true,
        academicScope: true,
        domain: DashboardCardDomain.iam,
        builder: (_, __, ___) => builder(),
      );

      expect(definition.requiredRole, 'TENANT_ADMIN');
      expect(definition.tenantWide, isTrue);
      expect(definition.academicScope, isTrue);
      expect(
          definition.requiredPermissions, same(DashboardCardPermissions.iam));
    });

    test('span defaults to null and can be overridden', () {
      final narrow = DashboardCardDefinition(
        id: 'test.narrow',
        title: 'Narrow',
        requiredPermissions: const [],
        span: 1,
        domain: DashboardCardDomain.identity,
        builder: (_, __, ___) => builder(),
      );
      final wide = DashboardCardDefinition(
        id: 'test.wide',
        title: 'Wide',
        requiredPermissions: const [],
        span: 3,
        domain: DashboardCardDomain.identity,
        builder: (_, __, ___) => builder(),
      );

      expect(narrow.span, 1);
      expect(wide.span, 3);
    });
  });
}
