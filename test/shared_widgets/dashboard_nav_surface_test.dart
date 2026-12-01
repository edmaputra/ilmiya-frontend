import 'package:flutter_test/flutter_test.dart';
import 'package:ilmiya_app/core/models/iam.dart';
import 'package:ilmiya_app/core/services/api_client.dart';
import 'package:ilmiya_app/core/services/iam_service.dart';
import 'package:ilmiya_app/core/services/mock_storage_service.dart';
import 'package:ilmiya_app/core/services/session_storage_service.dart';
import 'package:ilmiya_app/state/app_navigation_guard.dart';
import 'package:ilmiya_app/state/auth_notifier.dart';

class _ProfileIam extends IamService {
  _ProfileIam({
    required super.apiClient,
    required super.mockStorage,
    required List<String> permissions,
    required List<String> roles,
  })  : _permissions = permissions,
        _roles = roles;

  final List<String> _permissions;
  final List<String> _roles;

  @override
  Future<UserProfileResponse> getMe() async {
    return UserProfileResponse(
      id: 'u-nav-test',
      email: 'nav@ilmiya.edu',
      fullName: 'Nav Test User',
      tenantId: 'tenant-lincoln-high-001',
      roles: _roles,
      permissions: _permissions,
      scopes: const ['/CAMPUS_MAIN'],
    );
  }
}

Future<AuthNotifier> _loginAs({
  String tenantId = "tenant-lincoln-high-001",
  List<String> roles = const ['USER'],
  List<String> permissions = const ['student:profile:read'],
}) async {
  MockStorageService().reset();
  SessionStorageService().resetForTesting();
  final client = ApiClient()..isMockMode = true;
  client.tenantId = tenantId;
  final auth = AuthNotifier(
    apiClient: client,
    iamService: _ProfileIam(
      apiClient: client,
      mockStorage: MockStorageService(),
      permissions: permissions,
      roles: roles,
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

  group('Dashboard is in every surface for every authenticated role', () {
    test('core student with no admin rights', () async {
      final auth = await _loginAs(roles: ['STUDENT']);
      expect(
          AppNavigationGuard.canAccessTab(
              AppNavigationGuard.dashboardTab, auth),
          isTrue);
      expect(
          AppNavigationGuard.canViewTab(AppNavigationGuard.dashboardTab, auth),
          isTrue);
    });

    test('core teacher', () async {
      final auth = await _loginAs(roles: ['TEACHER']);
      expect(
          AppNavigationGuard.canViewTab(AppNavigationGuard.dashboardTab, auth),
          isTrue);
    });

    test('core principal / school admin', () async {
      final auth = await _loginAs(roles: ['SCHOOL_ADMIN']);
      expect(
          AppNavigationGuard.canViewTab(AppNavigationGuard.dashboardTab, auth),
          isTrue);
    });

    test('core tenant admin', () async {
      final auth = await _loginAs(roles: ['TENANT_ADMIN']);
      expect(
          AppNavigationGuard.canViewTab(AppNavigationGuard.dashboardTab, auth),
          isTrue);
    });

    test('bare scoped user with a single permission', () async {
      final auth = await _loginAs(
        roles: ['USER'],
        permissions: ['iam:user:read'],
      );
      expect(
          AppNavigationGuard.canViewTab(AppNavigationGuard.dashboardTab, auth),
          isTrue);
    });

    test('platform superadmin session', () async {
      final auth = AuthNotifier();
      await auth.loginAsPersona(DemoPersonaKey.superadmin);
      expect(
          AppNavigationGuard.canViewTab(AppNavigationGuard.dashboardTab, auth),
          isTrue);
    });

    test('unauthenticated session does not open the dashboard', () async {
      final auth = AuthNotifier();
      expect(
          AppNavigationGuard.canAccessTab(
              AppNavigationGuard.dashboardTab, auth),
          isFalse);
    });
  });
}
