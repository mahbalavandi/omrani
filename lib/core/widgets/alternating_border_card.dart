import 'package:flutter/material.dart';

Color alternatingBorderColor(
  BuildContext context,
  int index, {
  Color? backgroundColor,
}) {
  final colors = Theme.of(context).colorScheme;
  final primaryFirst = index.isEven;
  final primary = primaryFirst ? colors.primary : colors.tertiary;
  final alternate = primaryFirst ? colors.tertiary : colors.primary;
  if (primary != backgroundColor) return primary;
  if (alternate != backgroundColor) return alternate;
  if (colors.onSurface != backgroundColor) return colors.onSurface;
  return backgroundColor!.computeLuminance() > 0.5
      ? Colors.black
      : Colors.white;
}

class AlternatingBorderCard extends StatelessWidget {
  const AlternatingBorderCard({
    required this.color,
    required this.borderColor,
    required this.child,
    this.margin,
    super.key,
  });

  final Color color;
  final Color borderColor;
  final Widget child;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      margin: margin,
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          textDirection: TextDirection.ltr,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: child),
            SizedBox(width: 4, child: ColoredBox(color: borderColor)),
          ],
        ),
      ),
    );
  }
}
