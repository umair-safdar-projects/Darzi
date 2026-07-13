import 'package:flutter/material.dart';
import 'package:darzis/core/theme/app_colors.dart';

/// Reusable Bento Box tile — rounded container with soft elevation.
class BentoTile extends StatelessWidget {
  const BentoTile({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.color,
    this.gradient,
    this.borderColor,
    this.borderWidth = 1.0,
    this.radius = AppColors.bentoRadius,
    this.shadow,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderWidth;
  final double radius;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: gradient == null ? (color ?? AppColors.surface) : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? AppColors.border,
        width: borderWidth,
      ),
      boxShadow: shadow ?? AppColors.bentoShadow,
    );

    final content = Padding(
      padding: padding ?? AppColors.bentoPadding,
      child: child,
    );

    if (onTap == null) {
      return Container(decoration: decoration, child: content);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(decoration: decoration, child: content),
      ),
    );
  }
}

/// Section label for bento groupings — muted silver uppercase style.
class BentoSectionLabel extends StatelessWidget {
  const BentoSectionLabel(this.title, {super.key, this.fontSize});

  final String title;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: AppColors.textMuted,
          fontSize: fontSize ?? 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

/// Stat display helper — bold number + muted label.
class BentoStat extends StatelessWidget {
  const BentoStat({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.labelColor,
    this.valueSize = 28,
    this.labelSize = 12,
    this.subtitle,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final Color? labelColor;
  final double valueSize;
  final double labelSize;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            color: labelColor ?? AppColors.textMuted,
            fontSize: labelSize,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: TextStyle(
              color: AppColors.textMuted.withValues(alpha: 0.7),
              fontSize: labelSize - 1,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: valueSize,
            fontWeight: FontWeight.w800,
            height: 1.0,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
