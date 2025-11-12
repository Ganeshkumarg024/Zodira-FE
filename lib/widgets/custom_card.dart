import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Custom card widget with different variants and styling
class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final LinearGradient? gradient;
  final BorderRadius? borderRadius;
  final BoxBorder? border;
  final List<BoxShadow>? shadows;
  final VoidCallback? onTap;
  final CardVariant variant;

  const CustomCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.backgroundColor,
    this.gradient,
    this.borderRadius,
    this.border,
    this.shadows,
    this.onTap,
    this.variant = CardVariant.elevated,
  });

  @override
  Widget build(BuildContext context) {
    final cardContent = Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? _getBackgroundColor(),
        gradient: gradient ?? _getGradient(),
        borderRadius: borderRadius ?? BorderRadius.circular(_getBorderRadius()),
        border: border ?? _getBorder(),
        boxShadow: shadows ?? _getShadows(),
      ),
      padding: padding ?? _getPadding(),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: cardContent,
      );
    }

    return cardContent;
  }

  Color _getBackgroundColor() {
    switch (variant) {
      case CardVariant.elevated:
        return AppTheme.surfaceColor;
      case CardVariant.filled:
        return AppTheme.surfaceColor;
      case CardVariant.outlined:
        return Colors.transparent;
    }
  }

  LinearGradient? _getGradient() {
    // Return null for default, can be overridden by gradient parameter
    return null;
  }

  double _getBorderRadius() {
    switch (variant) {
      case CardVariant.elevated:
        return AppTheme.mediumBorderRadius;
      case CardVariant.filled:
        return AppTheme.mediumBorderRadius;
      case CardVariant.outlined:
        return AppTheme.mediumBorderRadius;
    }
  }

  BoxBorder? _getBorder() {
    switch (variant) {
      case CardVariant.outlined:
        return Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        );
      default:
        return null;
    }
  }

  List<BoxShadow> _getShadows() {
    switch (variant) {
      case CardVariant.elevated:
        return [AppTheme.mediumShadow];
      case CardVariant.filled:
        return [AppTheme.lightShadow];
      case CardVariant.outlined:
        return [];
    }
  }

  EdgeInsets _getPadding() {
    return const EdgeInsets.all(16);
  }
}

/// Card variants
enum CardVariant {
  elevated, // With shadow
  filled, // With light shadow
  outlined, // With border, no shadow
}
