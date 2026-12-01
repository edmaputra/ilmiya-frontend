import 'package:flutter/material.dart';
import 'package:kite_ui/kite_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';

/// Shared header for an implemented dashboard card: icon, title, optional
/// action button, then the body.
class DashboardCardShell extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  const DashboardCardShell({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final t = KiteText.of(context);

    return KiteCard(
      padding: padding ?? const EdgeInsets.all(KiteSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.forestSage.withOpacity(0.12),
                  borderRadius: KiteRadius.allMd,
                ),
                child: Icon(icon, size: 17, color: AppColors.forestSage),
              ),
              const SizedBox(width: KiteSpace.sm),
              Expanded(
                child: Text(
                  title,
                  style: t.small.copyWith(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: KiteSpace.md),
          child,
        ],
      ),
    );
  }
}

/// Tap target that sends the user to a destination tab.
class DashboardNavAction extends StatelessWidget {
  final String label;
  final int tabIndex;
  final VoidCallback onTap;

  const DashboardNavAction({
    super.key,
    required this.label,
    required this.tabIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = KiteColors.of(context);
    return TextButton.icon(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        visualDensity: VisualDensity.compact,
      ),
      onPressed: onTap,
      icon: Icon(LucideIcons.arrowRight, size: 13, color: c.primary),
      label: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
