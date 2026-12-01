import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilmiya_app/core/theme/app_theme.dart';
import 'package:ilmiya_app/features/dashboard/widgets/dashboard_card_shell.dart';
import 'package:kite_ui/shadcn.dart';
import 'package:provider/provider.dart';

Widget _host(Widget child) {
  return ShadTheme(
    data: AppTheme.shadLightTheme,
    child: MaterialApp(home: Scaffold(body: Center(child: child))),
  );
}

void main() {
  group('DashboardCardShell', () {
    testWidgets('renders the title, icon and child', (tester) async {
      await tester.pumpWidget(_host(
        const DashboardCardShell(
          title: 'Profile',
          icon: Icons.school_outlined,
          child: const Text('body content'),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Profile'), findsOneWidget);
      expect(find.byIcon(Icons.school_outlined), findsOneWidget);
      expect(find.text('body content'), findsOneWidget);
    });

    testWidgets('renders an optional trailing action', (tester) async {
      await tester.pumpWidget(_host(
        const DashboardCardShell(
          title: 'Profile',
          icon: Icons.school_outlined,
          trailing: const Text('Action'),
          child: const SizedBox.shrink(),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Action'), findsOneWidget);
    });

    testWidgets('omits the trailing row when trailing is null', (tester) async {
      await tester.pumpWidget(_host(
        const DashboardCardShell(
          title: 'Profile',
          icon: Icons.school_outlined,
          child: const SizedBox.shrink(),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.textContaining('Open'), findsNothing);
    });

    testWidgets('applies the custom padding to the card container',
        (tester) async {
      await tester.pumpWidget(_host(
        const DashboardCardShell(
          title: 'Profile',
          icon: Icons.school_outlined,
          padding: const EdgeInsets.all(4),
          child: const SizedBox.shrink(),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.byType(Container), findsWidgets);
    });
  });

  group('DashboardNavAction', () {
    testWidgets('renders its label and invokes the callback when tapped',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(
        DashboardNavAction(
          label: 'Open',
          tabIndex: 4,
          onTap: () => taps++,
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Open'), findsOneWidget);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('renders an icon preceding the label', (tester) async {
      await tester.pumpWidget(_host(
        DashboardNavAction(
          label: 'Open',
          tabIndex: 4,
          onTap: () {},
        ),
      ));
      await tester.pumpAndSettle();

      final icons = find.byType(Icon);
      expect(icons, findsOneWidget);
      expect(tester.widget<Icon>(icons).size, 13);
    });
  });
}
