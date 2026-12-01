import 'package:flutter/material.dart';
import 'package:kite_ui/kite_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../state/auth_notifier.dart';
import '../data/dashboard_data_provider.dart';

/// Role-aware welcome banner. Every value resolves through the provider
/// (which reads [AuthNotifier]); nothing comes from `AppState.currentUser`.
///
/// The "active term" badge only renders when the provider actually has a term;
/// there is no hardcoded "2025/2026 Term 2 Active" copy anymore. A role chip
/// replaces the old "FERPA & RBAC Verified" string, which was decorative.
class DashboardHeaderBanner extends StatelessWidget {
  final DashboardDataProvider provider;
  final AuthNotifier auth;

  const DashboardHeaderBanner({
    super.key,
    required this.provider,
    required this.auth,
  });

  @override
  Widget build(BuildContext context) {
    final c = KiteColors.of(context);
    final t = KiteText.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final title = provider.displayName;
    final school = provider.schoolName?.isNotEmpty == true
        ? provider.schoolName!
        : (provider.tenantName?.isNotEmpty == true
            ? provider.tenantName!
            : 'Your institution');
    final role = provider.roleLabel ?? 'USER';
    final term = provider.activeTerm;

    return Container(
      padding: EdgeInsets.all(MediaQuery.of(context).size.width < 500
          ? KiteSpace.md
          : KiteSpace.xl),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF262925) : Colors.white,
        borderRadius: KiteRadius.allLg,
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 700;
          final isMobile = constraints.maxWidth < 500;

          final textContent = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: KiteSpace.sm,
                runSpacing: KiteSpace.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  KiteBadge(role, tone: KiteTone.info),
                  if (term != null) KiteBadge(term, tone: KiteTone.success),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: c.muted,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.shieldCheck,
                            size: 12, color: AppColors.forestSage),
                        const SizedBox(width: 4),
                        Text(
                          auth.hasPermission('*') ? 'Full Access' : 'Scoped',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: c.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: KiteSpace.sm),
              Text(
                'Welcome back, $title',
                style: (isMobile ? t.h4 : t.h3)
                    .copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                '$school • ${auth.isPlatformSession ? 'Platform Operations' : 'School Information System'}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.muted.copyWith(fontSize: isMobile ? 11 : 13),
              ),
            ],
          );

          return isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: textContent),
                  ],
                )
              : textContent;
        },
      ),
    );
  }
}
