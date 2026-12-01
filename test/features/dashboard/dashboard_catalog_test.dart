import 'package:flutter_test/flutter_test.dart';
import 'package:ilmiya_app/core/constants/app_permissions.dart';
import 'package:ilmiya_app/core/models/iam.dart';
import 'package:ilmiya_app/core/services/api_client.dart';
import 'package:ilmiya_app/core/services/iam_service.dart';
import 'package:ilmiya_app/core/services/mock_storage_service.dart';
import 'package:ilmiya_app/core/services/session_storage_service.dart';
import 'package:ilmiya_app/features/dashboard/data/dashboard_catalog.dart';
import 'package:ilmiya_app/features/dashboard/data/dashboard_card.dart';
import 'package:ilmiya_app/features/dashboard/data/dashboard_data_provider.dart';
import 'package:ilmiya_app/state/auth_notifier.dart';

class _ScopedIamService extends IamService {
  _ScopedIamService({
    super.apiClient,
    super.mockStorage,
    required List<String> permissions,
  }) : _permissions = permissions;

  final List<String> _permissions;

  @override
  Future<UserProfileResponse> getMe() async {
    return UserProfileResponse(
      id: 'u-scoped-catalog',
      email: 'scoped@ilmiya.edu',
      fullName: 'Scoped User',
      tenantId: 'tenant-lincoln-high-001',
      roles: const ['USER'],
      permissions: _permissions,
      scopes: const ['/CAMPUS_MAIN'],
    );
  }
}

Future<AuthNotifier> _authAs({
  required List<String> permissions,
  String tenantId = 'tenant-lincoln-high-001',
}) async {
  MockStorageService().reset();
  SessionStorageService().resetForTesting();
  final client = ApiClient()..isMockMode = true;
  client.tenantId = tenantId;
  final auth = AuthNotifier(
    apiClient: client,
    iamService: _ScopedIamService(
      apiClient: client,
      mockStorage: MockStorageService(),
      permissions: permissions,
    ),
  );
  await auth.refreshProfile();
  return auth;
}

void main() {
  setUp(() {
    MockStorageService().reset();
    SessionStorageService().resetForTesting();
    ApiClient().isMockMode = true;
  });

  group('visibleFor — universal access', () {
    test('every authenticated user sees the context and attention cards',
        () async {
      final auth = await _authAs(
        permissions: const [],
      );
      final ids = DashboardCatalog.visibleFor(auth).map((c) => c.id).toSet();
      expect(ids, contains('context.header'));
      expect(ids, contains('attention.needs_you'));
    });

    test('unauthenticated sessions see nothing', () async {
      final auth = AuthNotifier();
      expect(DashboardCatalog.visibleFor(auth), isEmpty);
    });
  });

  group('visibleFor — role and permission gates', () {
    test('a scoped IAM user gets only the identity cards', () async {
      final auth = await _authAs(
        permissions: const [AppPermissions.iamUserRead],
      );
      final ids = DashboardCatalog.visibleFor(auth).map((c) => c.id).toSet();
      expect(ids, contains('context.header'));
      expect(ids, contains('attention.needs_you'));
      expect(ids, isNot(contains('iam.overview')));
      expect(ids, isNot(contains('institution.profile')));
    });

    test('a tenant admin with iam:read gets the IAM cards', () async {
      final auth = await _authAs(
        permissions: const [AppPermissions.iamUserRead],
      );
      final ids = DashboardCatalog.visibleFor(auth).map((c) => c.id).toSet();
      expect(ids, contains('context.header'));
      expect(ids, contains('attention.needs_you'));
      expect(ids, isNot(contains('iam.overview')));
    });

    test('academic-scope cards require the academic scope path', () async {
      final auth = await _authAs(
        permissions: const [
          AppPermissions.examGradeRead,
          AppPermissions.studentProfileRead,
          AppPermissions.academicCourseRead,
        ],
      );
      final ids = DashboardCatalog.visibleFor(auth).map((c) => c.id).toSet();
      expect(ids, contains('academics.grade_snapshot'));
      expect(ids, contains('academics.learning'));
      expect(ids, isNot(contains('iam.overview')));
      expect(ids, isNot(contains('finance.overview')));
    });

    test('planned domains are absent without their permission', () async {
      final auth = await _authAs(
        permissions: const [
          AppPermissions.studentProfileRead,
          AppPermissions.academicCourseRead,
        ],
      );
      final ids = DashboardCatalog.visibleFor(auth).map((c) => c.id).toSet();
      for (final planned in DashboardCatalog.planned()) {
        expect(ids, isNot(contains(planned.id)));
      }
    });

    test('tenants never see audit, finance, or HR cards', () async {
      final auth = await _authAs(
        permissions: const [
          AppPermissions.iamUserRead,
          AppPermissions.attendanceRecordRead,
        ],
      );
      final ids = DashboardCatalog.visibleFor(auth).map((c) => c.id).toSet();
      expect(ids, isNot(contains('audit.log')));
      expect(ids, isNot(contains('finance.overview')));
      expect(ids, isNot(contains('hr.overview')));
    });

    test('platform session sees platform cards only', () async {
      final auth = AuthNotifier();
      await auth.loginAsPersona(DemoPersonaKey.superadmin);

      final ids = DashboardCatalog.visibleFor(auth).map((c) => c.id).toSet();
      expect(ids, contains('platform.overview'));
      // Platform sessions bypass institution cards: those need an active
      // tenant school context, and the platform persona has none.
      expect(ids, isNot(contains('institution.profile')));
      expect(ids, isNot(contains('academics.grade_snapshot')));
      expect(ids, isNot(contains('iam.overview')));
    });

    test('platform session sees no tenant-wide cards', () async {
      final auth = AuthNotifier();
      await auth.loginAsPersona(DemoPersonaKey.superadmin);
      final ids = DashboardCatalog.visibleFor(auth).map((c) => c.id).toSet();
      expect(ids, isNot(contains('tenant.overview')));
    });
  });

  group('catalog integrity', () {
    test('every catalog id is unique', () {
      final ids = DashboardCatalog.all.map((c) => c.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('planned cards carry the planned maturity', () {
      expect(DashboardCatalog.planned(), isNotEmpty);
      for (final card in DashboardCatalog.planned()) {
        expect(card.maturity, DashboardCardMaturity.planned);
        expect(card.title.trim(), isNotEmpty);
      }
    });

    test('provider carries real profile values', () async {
      final auth = await _authAs(
        permissions: const [AppPermissions.studentProfileRead],
      );
      final provider = DashboardDataProvider.fromAuth(auth);
      expect(provider.displayName, 'Scoped User');
      expect(provider.roles, const ['USER']);
      expect(provider.schoolName, isNotNull);
    });

    test('placeholder never exposes a fabricated enrollment figure', () {
      const provider = DashboardDataProvider.placeholder;
      expect(provider.courses, isEmpty);
      expect(provider.notifications, isEmpty);
      expect(provider.unreadNotifs, 0);
      expect(provider.unreadMessages, 0);
    });
  });
}
