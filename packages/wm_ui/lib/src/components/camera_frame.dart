import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

enum WmCorner {
  topLeft('top-left'),
  topRight('top-right'),
  bottomRight('bottom-right'),
  bottomLeft('bottom-left');

  const WmCorner(this.label);

  final String label;
}

/// A camera preview with a document guide whose corners light up as found.
class WmCameraFrame extends StatelessWidget {
  const WmCameraFrame({
    super.key,
    required this.child,
    this.found = const {},
    this.cutOff,
    this.aspectRatio = 4 / 3,
  });

  /// The preview, or a stand-in when there is no camera.
  final Widget child;
  final Set<WmCorner> found;

  /// A corner outside the picture, marked as the one to fix.
  final WmCorner? cutOff;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final missing = WmCorner.values.where((corner) => !found.contains(corner));

    return Semantics(
      label: missing.isEmpty
          ? 'Camera. All four corners found'
          : 'Camera. Missing ${missing.map((m) => m.label).join(', ')} corner',
      child: ClipRRect(
        borderRadius: WmRadius.card,
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              child,
              CustomPaint(
                // The preview is always dark, so these don't follow the theme.
                painter: _GuidePainter(
                  found: found,
                  cutOff: cutOff,
                  foundColor: WmColors.dark.success,
                  cutOffColor: WmColors.dark.error,
                  missingColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidePainter extends CustomPainter {
  const _GuidePainter({
    required this.found,
    required this.cutOff,
    required this.foundColor,
    required this.cutOffColor,
    required this.missingColor,
  });

  final Set<WmCorner> found;
  final WmCorner? cutOff;
  final Color foundColor;
  final Color cutOffColor;
  final Color missingColor;

  @override
  void paint(Canvas canvas, Size size) {
    const arm = 28.0;
    final guide = Rect.fromLTWH(
      0,
      0,
      size.width,
      size.height,
    ).deflate(WmSpace.xl);

    for (final corner in WmCorner.values) {
      final (point, dx, dy) = switch (corner) {
        WmCorner.topLeft => (guide.topLeft, arm, arm),
        WmCorner.topRight => (guide.topRight, -arm, arm),
        WmCorner.bottomRight => (guide.bottomRight, -arm, -arm),
        WmCorner.bottomLeft => (guide.bottomLeft, arm, -arm),
      };
      final isFound = found.contains(corner);
      canvas.drawPath(
        Path()
          ..moveTo(point.dx + dx, point.dy)
          ..lineTo(point.dx, point.dy)
          ..lineTo(point.dx, point.dy + dy),
        Paint()
          ..color = corner == cutOff
              ? cutOffColor
              : isFound
              ? foundColor
              : missingColor
          ..style = PaintingStyle.stroke
          // Thicker as well as greener, so colour isn't the only cue.
          ..strokeWidth = isFound ? 6 : 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_GuidePainter old) =>
      old.found != found ||
      old.cutOff != cutOff ||
      old.foundColor != foundColor ||
      old.cutOffColor != cutOffColor ||
      old.missingColor != missingColor;
}
