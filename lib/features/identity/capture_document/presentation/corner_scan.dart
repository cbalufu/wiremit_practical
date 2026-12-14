import 'package:wm_ui/components.dart';

/// What the scanner sees so far. Ready once all four corners are [found].
typedef CornerScan = ({Set<WmCorner> found, WmCorner? cutOff});

const CornerScan nothingFound = (found: {}, cutOff: null);

bool allCornersFound(CornerScan scan) =>
    scan.found.length == WmCorner.values.length;

const _order = [
  WmCorner.topLeft,
  WmCorner.topRight,
  WmCorner.bottomLeft,
  WmCorner.bottomRight,
];

/// Pretends to find the corners one at a time. A real detector would take the
/// camera's frames and report the same thing.
///
/// With [cutOff] the last corner is never found.
Stream<CornerScan> simulatedCornerScan({required bool cutOff}) =>
    Stream.periodic(const Duration(milliseconds: 600), (tick) {
      final isLast = tick == _order.length - 1;
      return (
        found: _order.take(cutOff && isLast ? tick : tick + 1).toSet(),
        cutOff: cutOff && isLast ? _order.last : null,
      );
    }).take(_order.length);
