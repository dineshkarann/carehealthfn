import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final double? elevation;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final BorderSide? borderSide;

  const CustomCard({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.elevation,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius,
    this.borderSide,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardBorderRadius = borderRadius ?? BorderRadius.circular(16);
    
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: elevation ?? 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Card(
        color: color ?? theme.cardTheme.color,
        elevation: 0, // Handled by container shadow
        shape: RoundedRectangleBorder(
          borderRadius: cardBorderRadius,
          side: borderSide ?? theme.cardTheme.shape?.let((s) {
            if (s is RoundedRectangleBorder) {
              return s.side;
            }
            return BorderSide.none;
          }) ?? const BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: cardBorderRadius,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

// Simple extension helper
extension LetExtension<T> on T {
  R let<R>(R Function(T) block) => block(this);
}
