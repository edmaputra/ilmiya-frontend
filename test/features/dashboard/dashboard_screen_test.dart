import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilmiya_app/core/models/iam.dart';
import 'package:ilmiya_app/core/theme/app_theme.dart';
import 'package:ilmiya_app/features/dashboard/presentation/dashboard_screen.dart';
import 'package:ilmiya_app/state/app_state.dart';
import 'package:ilmiya_app/state/auth_notifier.dart';
import 'package:kite_ui/shadcn.dart';
import 'package:provider/provider.dart';

void main() {
  Widget buildTestableWidget({AuthNotifier? auth}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => auth ?? AuthNotifier()),
      ],
      child: ShadTheme(
        data: AppTheme.shadLightTheme,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.0),
            ),
            child: child!,
          ),
          home: const Scaffold(
            body: DashboardScreen(),
          ),
        ),
      ),
    );
  }

  testWidgets('DashboardScreen renders welcome header and KPI stat cards',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthNotifier();
    await auth.loginAsPersona(DemoPersonaKey.principal);
    await tester.pumpWidget(buildTestableWidget(auth: auth));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    // The greeting comes from the IAM profile, not a hardcoded role or term.
    expect(find.textContaining('Welcome back'), findsOneWidget);
    expect(find.textContaining('Prof. Marcus Chen'), findsNWidgets(2));
    expect(find.textContaining('School profile'), findsOneWidget);
    // Legacy demo copy is gone.
    expect(find.textContaining('FERPA & RBAC Verified'), findsNothing);
    expect(find.textContaining('2025/2026 Term 2 Active'), findsNothing);
    // No fabricated enrollment figure survives.
    expect(find.textContaining('1,248'), findsNothing);
    // IAM overview is tenant-admin only; a principal must not see it.
    expect(find.textContaining('IAM overview'), findsNothing);
  });

  testWidgets(
      'DashboardScreen renders welcome header and alert card on mobile (360x740) without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthNotifier();
    await auth.loginAsPersona(DemoPersonaKey.principal);
    await tester.pumpWidget(buildTestableWidget(auth: auth));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.textContaining('Welcome back'), findsOneWidget);
    expect(find.textContaining('Prof. Marcus Chen'), findsNWidgets(2));
    expect(find.textContaining('School profile'), findsOneWidget);
    expect(find.textContaining('Final Term Capstone'), findsNothing);
  });
}
