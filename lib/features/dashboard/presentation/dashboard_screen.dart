import 'package:flutter/material.dart';
import 'package:kite_ui/kite_ui.dart';
import 'package:provider/provider.dart';

import '../../../state/app_state.dart';
import '../../../state/auth_notifier.dart';
import '../data/dashboard_catalog.dart';
import '../data/dashboard_card.dart';
import '../data/dashboard_data_provider.dart';
import '../widgets/dashboard_activity_sidebar.dart';
import '../widgets/dashboard_courses_section.dart';
import '../widgets/dashboard_header_banner.dart';
import '../widgets/dashboard_kpi_grid.dart';

/// Universal, permission-synced landing dashboard.
///
/// The screen watches [AuthNotifier] and [AppState], builds one
/// [DashboardDataProvider], and asks [DashboardCatalog] which cards the
/// current session may see. Nothing here reads `AppState.currentUser`.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final state = context.watch<AppState>();
    final isMobile = KiteBreak.isMobile(context);

    final provider = DashboardDataProvider.demo(auth, state);
    final cards = DashboardCatalog.visibleFor(auth);
    if (cards.isEmpty) {
      return const Center(child: Text('Nothing to show for this session yet.'));
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? KiteSpace.sm : KiteSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardHeaderBanner(provider: provider, auth: auth),

          const SizedBox(height: KiteSpace.xl),

          DashboardKpiGrid(provider: provider),

          const SizedBox(height: KiteSpace.xl),

          // Course / schedule region only when the session holds academic
          // scope; the catalog already filtered the cards, so check directly.
          if (_showsAcademics(cards)) ...[
            if (isMobile)
              Column(
                children: [
                  DashboardCoursesSection(provider: provider, state: state),
                  const SizedBox(height: KiteSpace.xl),
                  DashboardActivitySidebar(provider: provider, state: state),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: DashboardCoursesSection(
                        provider: provider, state: state),
                  ),
                  const SizedBox(width: KiteSpace.xl),
                  Expanded(
                    flex: 5,
                    child: DashboardActivitySidebar(
                        provider: provider, state: state),
                  ),
                ],
              ),
            const SizedBox(height: KiteSpace.xl),
          ],

          // Remaining catalog cards in a responsive wrap.
          LayoutBuilder(
            builder: (context, constraints) {
              final span = constraints.maxWidth >= 1024 ? 3 : 1;
              return Wrap(
                spacing: KiteSpace.lg,
                runSpacing: KiteSpace.lg,
                children: [
                  for (final card in cards)
                    SizedBox(
                      width: _cardWidth(card, constraints.maxWidth, span),
                      child: card.builder(context, provider, auth),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  bool _showsAcademics(List<DashboardCardDefinition> cards) {
    return cards.any((card) =>
        card.domain == DashboardCardDomain.academics ||
        card.domain == DashboardCardDomain.attention);
  }

  double _cardWidth(
    DashboardCardDefinition card,
    double maxWidth,
    int columns,
  ) {
    final span = card.span ?? 1;
    final gap = KiteSpace.lg * (columns - 1);
    final unit = (maxWidth - gap) / columns;
    return (unit * span) + (span - 1) * KiteSpace.lg;
  }
}
