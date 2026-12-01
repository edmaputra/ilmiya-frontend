import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../state/app_navigation_guard.dart';
import '../state/app_state.dart';
import '../state/auth_notifier.dart';
import 'navigation/header_brand_title.dart';
import 'navigation/header_mode_pill.dart';
import 'navigation/header_nav_pill.dart';
import 'navigation/header_persona_menu.dart';
import 'navigation/header_tenant_switcher_dialog.dart';

class HeaderNavBar extends StatelessWidget implements PreferredSizeWidget {
  const HeaderNavBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final auth = context.watch<AuthNotifier>();
    final isDesktop = MediaQuery.of(context).size.width >= 960;
    final isTablet = MediaQuery.of(context).size.width >= 640;

    final currentUser = auth.user;
    final actorName = currentUser?.fullName.isNotEmpty == true
        ? currentUser!.fullName
        : appState.currentUser.name;
    final primaryRole = auth.roles.isNotEmpty
        ? auth.roles.first
        : appState.currentUser.role.displayName;

    final tenantDisplayName =
        auth.tenantName.isNotEmpty ? auth.tenantName : auth.schoolName;
    final shortTenantName =
        auth.tenantName.isNotEmpty ? auth.tenantName : auth.schoolName;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xF2FAF9F6),
        border: Border(bottom: BorderSide(color: AppColors.borderLight)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SafeArea(
        child: Row(
          children: [
            HeaderBrandTitle(
              isDesktop: isDesktop,
              tenantDisplayName: tenantDisplayName,
            ),
            const SizedBox(width: 8),

            // Navigation Tabs (Desktop Web)
            if (isDesktop)
              Expanded(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderMedium),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Builder(
                        builder: (context) {
                          final tabs = <(
                            int tab,
                            String label,
                            IconData icon,
                            String? tag,
                          )>[
                            (
                              AppNavigationGuard.dashboardTab,
                              'Dashboard',
                              Icons.dashboard_customize,
                              null,
                            ),
                            (
                              AppNavigationGuard.schoolProfileTab,
                              'School Profile',
                              Icons.account_balance_outlined,
                              null,
                            ),
                            (
                              AppNavigationGuard.academicYearsTab,
                              'Academic Years',
                              Icons.calendar_month_outlined,
                              null,
                            ),
                            (
                              AppNavigationGuard.iamTab,
                              'IAM Console',
                              Icons.admin_panel_settings_outlined,
                              null,
                            ),
                            (
                              AppNavigationGuard.previewsTab,
                              'Feature Previews',
                              Icons.science_outlined,
                              'Labs',
                            ),
                          ];

                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final entry in tabs)
                                if (AppNavigationGuard.canAccessTab(
                                    entry.$1,
                                    auth))
                                  HeaderNavPill(
                                    label: entry.$2,
                                    tabIndex: entry.$1,
                                    icon: entry.$3,
                                    isActive:
                                        appState.currentTab == entry.$1,
                                    tag: entry.$4,
                                  ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

            // Right Controls: Mode Toggle, Tenant Badge, Actor Profile
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isTablet) ...[
                  const HeaderModePill(),
                  const SizedBox(width: 8),
                ],

                // Tenant Badge / Switcher
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => HeaderTenantSwitcherDialog.show(context, auth),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderMedium),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.domain_rounded,
                          size: 13,
                          color: AppColors.forestSage,
                        ),
                        const SizedBox(width: 4),
                        ConstrainedBox(
                          constraints:
                              BoxConstraints(maxWidth: isTablet ? 120 : 75),
                          child: Text(
                            shortTenantName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.swap_vert,
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Actor Profile & Persona Switcher Menu
                HeaderPersonaMenu(
                  auth: auth,
                  actorName: actorName,
                  primaryRole: primaryRole,
                  isTablet: isTablet,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
