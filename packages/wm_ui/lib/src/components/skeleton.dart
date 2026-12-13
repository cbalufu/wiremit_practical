import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

/// A placeholder in the shape of content that is still loading.
///
/// It pulses gently, or stays still when the person has reduced motion on.
/// Hidden from screen readers: wrap a group in [WmSkeletonGroup] to announce
/// the wait once.
class WmSkeleton extends StatefulWidget {
  const WmSkeleton({super.key, this.width, this.height = 16});

  final double? width;
  final double height;

  @override
  State<WmSkeleton> createState() => _WmSkeletonState();
}

class _WmSkeletonState extends State<WmSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.5,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FadeTransition(
      opacity: _pulse,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: context.wmColors.disabled,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
        ),
      ),
    ),
  );
}

/// Announces one loading message for all the skeletons inside it.
class WmSkeletonGroup extends StatelessWidget {
  const WmSkeletonGroup({
    super.key,
    required this.child,
    this.label = 'Loading',
  });

  final Widget child;
  final String label;

  @override
  Widget build(BuildContext context) =>
      Semantics(label: label, liveRegion: true, container: true, child: child);
}
