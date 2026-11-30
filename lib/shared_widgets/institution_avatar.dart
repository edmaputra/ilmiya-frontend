import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/constants/app_colors.dart';

/// Displays an institution's (foundation or school) logo image with graceful
/// fallback to a styled icon container when [logoUrl] is empty or fails to load.
class InstitutionAvatar extends StatelessWidget {
  final String? logoUrl;
  final String name;
  final IconData fallbackIcon;
  final double size;
  final double borderRadius;
  final double? iconSize;
  final Color? backgroundColor;
  final Color? iconColor;

  const InstitutionAvatar({
    super.key,
    this.logoUrl,
    this.name = '',
    this.fallbackIcon = LucideIcons.landmark,
    this.size = 40,
    this.borderRadius = 10,
    this.iconSize,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.forestSage.withOpacity(0.12);
    final fg = iconColor ?? AppColors.forestSage;
    final trimmedUrl = logoUrl?.trim() ?? '';

    if (trimmedUrl.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: bg,
          border: Border.all(
            color: AppColors.forestSage.withOpacity(0.2),
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.network(
          trimmedUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallback(bg, fg),
        ),
      );
    }

    return _buildFallback(bg, fg);
  }

  Widget _buildFallback(Color bg, Color fg) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: bg,
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          size: iconSize ?? (size * 0.5),
          color: fg,
        ),
      ),
    );
  }
}
