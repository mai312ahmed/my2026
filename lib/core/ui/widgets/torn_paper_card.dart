import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../torn_paper_clipper.dart';

class TornPaperCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final double elevation;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const TornPaperCard({
    super.key,
    required this.child,
    this.color,
    this.elevation = 2.0,
    this.margin,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = PhysicalShape(
      clipper: TornPaperClipper(),
      color: color ?? AppTheme.tornPaperColor,
      elevation: elevation,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      child: Container(padding: padding, child: child),
    );

    if (margin != null) {
      content = Padding(padding: margin!, child: content);
    }

    if (onTap != null) {
      content = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    return content;
  }
}
