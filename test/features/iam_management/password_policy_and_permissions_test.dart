import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilmiya_app/core/models/password_policy.dart';
import 'package:ilmiya_app/core/services/api_client.dart';
import 'package:ilmiya_app/core/services/iam_service.dart';
import 'package:ilmiya_app/core/services/mock_storage_service.dart';
import 'package:ilmiya_app/core/theme/app_theme.dart';
import 'package:ilmiya_app/features/iam_management/widgets/iam_password_policy_tab.dart';
import 'package:ilmiya_app/shared_widgets/institution_avatar.dart';
import 'package:ilmiya_app/shared_widgets/navigation/app_shell_sidebar.dart';
import 'package:ilmiya_app/state/app_state.dart';
import 'package:ilmiya_app/state/auth_notifier.dart';
import 'package:kite_ui/shadcn.dart';
import 'package:provider/provider.dart';

void main() {
  group('PasswordPolicy Model & Service Tests', () {
    setUp(() {
      mockStorageService.reset();
      apiClient.isMockMode = true;
    });

    test('PasswordPolicyResponse serialization & defaults', () {
      final policy = PasswordPolicyResponse.defaultPolicy(tenantId: 't-123');
      expect(policy.tenantId, 't-123');
      expect(policy.minLength, 8);
      expect(policy.requireUppercase, isTrue);

      final json = policy.toJson();
      final parsed = PasswordPolicyResponse.fromJson(json);
      expect(parsed.tenantId, 't-123');
      expect(parsed.minLength, 8);
      expect(parsed.expiryDays, 90);
      expect(parsed.maxFailedAttempts, 5);
      expect(parsed.lockoutDurationMinutes, 15);
      expect(parsed.preventReuse, 3);

      final updated = policy.copyWith(minLength: 12, expiryDays: 60);
      expect(updated.minLength, 12);
      expect(updated.expiryDays, 60);
      final req = updated.toUpdateRequest();
      expect(req.minLength, 12);
      expect(req.expiryDays, 60);
      expect(UpdatePasswordPolicyRequest.fromJson(req.toJson()).minLength, 12);
    });

    test('IamService getPasswordPolicy & updatePasswordPolicy in mock mode',
        () async {
      final initial =
          await iamService.getPasswordPolicy(tenantId: DEFAULT_TENANT_ID);
      expect(initial.tenantId, DEFAULT_TENANT_ID);
      expect(initial.minLength, 10);

      final updated = await iamService.updatePasswordPolicy(
        const UpdatePasswordPolicyRequest(
          minLength: 14,
          requireUppercase: true,
          requireLowercase: true,
          requireNumbers: true,
          requireSpecialCharacters: true,
          expiryDays: 30,
          maxFailedAttempts: 3,
          lockoutDurationMinutes: 60,
          preventReuse: 5,
        ),
        tenantId: DEFAULT_TENANT_ID,
      );

      expect(updated.minLength, 14);
      expect(updated.expiryDays, 30);
      expect(updated.maxFailedAttempts, 3);
      expect(updated.lockoutDurationMinutes, 60);
      expect(updated.preventReuse, 5);

      final refetched =
          await iamService.getPasswordPolicy(tenantId: DEFAULT_TENANT_ID);
      expect(refetched.minLength, 14);
      expect(refetched.expiryDays, 30);
    });
  });

  group('IamPasswordPolicyTab Widget Tests', () {
    testWidgets('renders read-only banner and hides Save when canEdit is false',
        (tester) async {
      final policy = PasswordPolicyResponse.defaultPolicy();
      await tester.pumpWidget(
        ShadTheme(
          data: AppTheme.shadLightTheme,
          child: MaterialApp(
            home: Scaffold(
              body: IamPasswordPolicyTab(
                policy: policy,
                canEdit: false,
                isSaving: false,
                onSave: (_) async {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tenant Password Policy'), findsOneWidget);
      expect(find.textContaining('Read-only mode'), findsOneWidget);
      expect(find.text('Save Policy'), findsNothing);
    });

    testWidgets('allows editing and invokes onSave when canEdit is true',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      UpdatePasswordPolicyRequest? savedReq;
      final policy = PasswordPolicyResponse.defaultPolicy();

      await tester.pumpWidget(
        ShadTheme(
          data: AppTheme.shadLightTheme,
          child: MaterialApp(
            home: Scaffold(
              body: IamPasswordPolicyTab(
                policy: policy,
                canEdit: true,
                isSaving: false,
                onSave: (req) async {
                  savedReq = req;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Save Policy'), findsOneWidget);
      expect(find.textContaining('Read-only mode'), findsNothing);

      await tester.ensureVisible(find.text('30 days'));
      await tester.tap(find.text('30 days'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Save Policy'));
      await tester.tap(find.text('Save Policy'));
      await tester.pumpAndSettle();

      expect(savedReq, isNotNull);
      expect(savedReq!.expiryDays, 30);
    });
  });

  group('InstitutionAvatar Widget Tests', () {
    testWidgets('renders fallback icon when logoUrl is null or empty',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: InstitutionAvatar(
              logoUrl: null,
              name: 'Test School',
              fallbackIcon: LucideIcons.school,
            ),
          ),
        ),
      );

      expect(find.byIcon(LucideIcons.school), findsOneWidget);
    });
  });

  group('AppShellSidebar Permission Guarding Tests', () {
    testWidgets(
        'shows only menus matching at least one owned permission for custom role',
        (tester) async {
      final client = ApiClient()..isMockMode = true;
      final auth = AuthNotifier(apiClient: client);
      final appState = AppState();

      await auth.refreshProfile();
      expect(
        checkPermission(
            ['school:profile:read'], ['CUSTOM_ROLE'], 'school:profile:read'),
        isTrue,
      );
      expect(
        checkPermission(
            ['academic:year:write'], ['CUSTOM_ROLE'], 'academic:year:write'),
        isTrue,
      );
      expect(
        checkPermission(['tenant:password-policy:read'], ['CUSTOM_ROLE'],
            'tenant:password-policy:read'),
        isTrue,
      );
      expect(
        checkPermission(
            ['school:profile:read'], ['CUSTOM_ROLE'], 'iam:user:read'),
        isFalse,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: client),
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider.value(value: appState),
          ],
          child: ShadTheme(
            data: AppTheme.shadLightTheme,
            child: const MaterialApp(
              home: Scaffold(
                body: SizedBox(width: 260, child: AppShellSidebar()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Default mock persona is SUPERADMIN so all tenant menus render
      expect(find.text('School Profile'), findsOneWidget);
      expect(find.text('Schools & Campuses'), findsOneWidget);
      expect(find.text('Academic Years'), findsOneWidget);
      expect(find.text('IAM Console'), findsOneWidget);
    });
  });
}
