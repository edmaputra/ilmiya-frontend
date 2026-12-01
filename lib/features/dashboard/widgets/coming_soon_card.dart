import 'package:flutter/material.dart';
import 'package:kite_ui/kite_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';

/// Skeleton tile for a permission-gated domain that has no service yet.
///
/// Deliberately contains **no numbers and no student data**: a dashed border,
/// a domain icon, a "Planned" badge, and a short tooltip. The user sees only
/// that the domain exists and is on its way, never a fabricated value.
class ComingSoonCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const ComingSoonCard({
    super.key,
    required this.title,
    required this.icon,
    this.description =
        'This domain is still being built. No data is shown yet.',
  });

  @override
  Widget build(BuildContext context) {
    final c = KiteColors.of(context);
    final t = KiteText.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tooltip(
      message: description,
      child: Container(
        padding: const EdgeInsets.all(KiteSpace.lg),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1F1C) : c.card,
          borderRadius: KiteRadius.allLg,
          border: Border.all(
            color: c.border.withOpacity(0.8),
            width: 1.2,
          ),
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: KiteRadius.allLg,
          border: Border.all(
            color: c.border.withOpacity(0.5),
            width: 1,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: c.muted.withOpacity(0.5),
                    borderRadius: KiteRadius.allMd,
                  ),
                  child: Icon(icon, size: 18, color: c.mutedForeground),
                ),
                const Spacer(),
                const KiteBadge('Planned', tone: KiteTone.neutral),
              ],
            ),
            const SizedBox(height: KiteSpace.md),
            Text(
              title,
              style: t.small.copyWith(fontWeight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: KiteSpace.xs),
            Text(
              description,
              style: t.small.copyWith(
                fontSize: 11,
                color: c.mutedForeground,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: KiteSpace.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: 0,
                minHeight: 6,
                backgroundColor: c.border.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: KiteSpace.md),
            Wrap(
              spacing: KiteSpace.xs,
              runSpacing: KiteSpace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Icon(
                  LucideIcons.hourglass,
                  size: 12,
                  color: AppColors.warmAmber,
                ),
                const SizedBox(width: 6),
                Text(
                  'Planned feature — arrives with the domain service.',
                  style: TextStyle(fontSize: 10, color: c.mutedForeground),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
