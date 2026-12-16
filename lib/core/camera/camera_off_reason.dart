/// Why a camera step shows no camera.
enum CameraOffReason {
  /// Needs permission, and hasn't been turned down on this visit.
  notAsked,

  /// Turned down, but can be asked again.
  denied,

  /// Turned down for good: only the phone's settings can change it.
  blocked,

  /// Allowed, but there is no camera or it wouldn't start.
  unavailable,
}
