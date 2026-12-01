import 'package:flutter/material.dart';
import 'package:kite_ui/kite_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/models/notification_item.dart';
import '../../../state/app_navigation_guard.dart';
import '../../../state/app_state.dart';
import '../data/dashboard_data_provider.dart';
import 'schedule_widget.dart';

/// Activity sidebar: today's schedule plus the live notification feed.
///
/// Both come from [DashboardDataProvider]; navigation targets use the
/// [AppNavigationGuard] constants, not bare literals.
class DashboardActivitySidebar extends StatelessWidget {
  final DashboardDataProvider provider;
  final AppState state;

  const DashboardActivitySidebar({
    super.key,
    required this.provider,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final c = KiteColors.of(context);
    final t = KiteText.of(context);
    final isMobile = KiteBreak.isMobile(context);

    return Column(
      children: [
        ScheduleWidget(provider: provider),
        const SizedBox(height: KiteSpace.xl),
        KiteCard(
          padding: EdgeInsets.all(isMobile ? KiteSpace.md : KiteSpace.xl),
          title: 'Live Activity & Notifications',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (provider.notifications.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Nothing needs your attention right now.',
                    style: t.muted,
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: provider.notifications.take(3).length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: KiteSpace.sm),
                  itemBuilder: (context, index) {
                    final notif = provider.notifications[index];
                    final isMsg =
                        notif.category == NotificationCategory.message;

                    return InkWell(
                      borderRadius: KiteRadius.allMd,
                      onTap: () => state.setTab(
                        isMsg
                            ? AppNavigationGuard.messagesTab
                            : AppNavigationGuard.notificationsTab,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(KiteSpace.md),
                        decoration: BoxDecoration(
                          color: notif.read
                              ? c.background
                              : c.muted.withOpacity(0.5),
                          borderRadius: KiteRadius.allMd,
                          border: Border.all(color: c.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    notif.title,
                                    style: t.small
                                        .copyWith(fontWeight: FontWeight.w700),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  notif.timestamp,
                                  style: t.muted.copyWith(fontSize: 10),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notif.message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: t.muted.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: KiteSpace.sm),
              Center(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                  onPressed: () =>
                      state.setTab(AppNavigationGuard.notificationsTab),
                  icon: const Icon(LucideIcons.arrowRight, size: 14),
                  label: const Text('View All Notifications',
                      style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
