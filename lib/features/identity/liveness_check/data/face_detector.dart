import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/selfie_check_mode.dart';
import '../domain/face_reading.dart';
import '../domain/liveness_prompt.dart';

/// Watches the camera and says what face, if any, it sees.
abstract interface class FaceDetector {
  /// Readings for as long as they're listened to. [asking] is the prompt on
  /// screen now; a real detector ignores it.
  Stream<FaceReading> watch(LivenessPrompt Function() asking);
}

/// How the simulated person behaves.
enum SimulatedSelfie {
  /// Does each pose a moment after it is asked for.
  follows,

  /// Keeps looking straight ahead, so every prompt runs out of time.
  staysStill,

  /// Someone else leans in during the second prompt.
  secondFace,
}

/// Pretends to watch a face, as the brief allows. A real detector would read
/// the camera's frames and report the same readings.
class SimulatedFaceDetector implements FaceDetector {
  const SimulatedFaceDetector({
    this.behaviour = SimulatedSelfie.follows,
    this.tick = const Duration(milliseconds: 250),
  });

  final SimulatedSelfie behaviour;

  /// Time between readings, like the gap between analysed frames.
  final Duration tick;

  /// Readings spent looking ahead before the pose, like reading the prompt.
  static const int _reactionTicks = 3;

  @override
  Stream<FaceReading> watch(LivenessPrompt Function() asking) {
    LivenessPrompt? shown;
    var promptsSeen = 0;
    var ticksOnPrompt = 0;

    return Stream.periodic(tick, (_) {
      final prompt = asking();
      if (prompt != shown) {
        shown = prompt;
        promptsSeen++;
        ticksOnPrompt = 0;
      } else {
        ticksOnPrompt++;
      }
      final reacting = ticksOnPrompt < _reactionTicks;

      return switch (behaviour) {
        SimulatedSelfie.staysStill => const OneFace(),
        SimulatedSelfie.secondFace when promptsSeen >= 2 && !reacting =>
          const SeveralFaces(),
        _ => reacting ? const OneFace() : OneFace(prompt),
      };
    });
  }
}

/// The simulated detector, set by the selfie debug switch.
final faceDetectorProvider = Provider<FaceDetector>(
  (ref) => SimulatedFaceDetector(
    behaviour: switch (ref.watch(selfieCheckModeProvider)) {
      SelfieCheckMode.pass => SimulatedSelfie.follows,
      SelfieCheckMode.timesOut => SimulatedSelfie.staysStill,
      SelfieCheckMode.secondFace => SimulatedSelfie.secondFace,
    },
  ),
);
