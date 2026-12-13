import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

/// A rounded surface that groups related content on a screen.
class WmPanel extends StatelessWidget {
  const WmPanel({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Material(
    color: context.wmColors.surface,
    borderRadius: WmRadius.card,
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: padding ?? EdgeInsets.zero,
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}
