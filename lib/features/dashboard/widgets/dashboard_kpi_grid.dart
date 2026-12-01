import 'package:flutter/material.dart';
import 'package:kite_ui/kite_ui.dart';

import '../data/dashboard_data_provider.dart';

/// KPI stat grid built from plain containers rather than [KiteStatGrid].
///
/// `KiteStatGrid` lays tiles out inside a fixed-height `Row` and `KiteStat`
/// nests an `Expanded` in a `Column`, which overflows at small tile heights.
/// The dashboard uses its own row of tiles so a shrinking viewport cannot
/// produce a rendering overflow.
class DashboardKpiGrid extends StatelessWidget {
  final DashboardDataProvider provider;

  const DashboardKpiGrid({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 520;
    const double gap = KiteSpace.md;
    final totalWidth = MediaQuery.sizeOf(context).width -
        MediaQuery.paddingOf(context).left -
        MediaQuery.paddingOf(context).right -
        (isMobile ? 0.0 : KiteSpace.xl * 2);

    final columns = totalWidth > 900 ? 4 : (totalWidth > 480 ? 2 : 1);
    final tileWidth = (totalWidth - gap * (columns - 1)) / columns;
    final tiles = <_KpiTile>[
      _KpiTile(
        label: 'Active Courses',
        value: DashboardValueFormatter.whole(provider.courses.length),
        caption: provider.courses.isEmpty
            ? 'No lesson data yet'
            : 'From your lessons',
      ),
      _KpiTile(
        label: 'Unread Notifications',
        value: DashboardValueFormatter.whole(provider.unreadNotifs),
        caption: provider.unreadNotifs == 0
            ? 'All caught up'
            : 'Needs your attention',
      ),
      _KpiTile(
        label: 'Unread Messages',
        value: DashboardValueFormatter.whole(provider.unreadMessages),
        caption:
            provider.unreadMessages == 0 ? 'All caught up' : 'New messages',
      ),
      _KpiTile(
        label: 'Attendance',
        value: DashboardValueFormatter.pct(provider.attendanceRate),
        caption: provider.attendanceRate == null
            ? 'Not tracked for this session'
            : 'This period',
      ),
    ];

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final tile in tiles)
          SizedBox(width: tileWidth, child: tile.build(context)),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final String caption;

  const _KpiTile({
    required this.label,
    required this.value,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final c = KiteColors.of(context);
    final t = KiteText.of(context);

    return Container(
      height: 118,
      padding: const EdgeInsets.all(KiteSpace.lg),
      decoration: BoxDecoration(
        color: c.card,
        border: Border.all(color: c.border),
        borderRadius: KiteRadius.allLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: t.muted.copyWith(fontSize: 12)),
          Text(
            value,
            style: t.h3.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.small.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
