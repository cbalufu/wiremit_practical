/// What the review decided.
sealed class IdentityDecision {
  const IdentityDecision();
}

final class IdentityVerified extends IdentityDecision {
  const IdentityVerified();
}

/// A person needs to look. The answer comes later.
final class IdentityInReview extends IdentityDecision {
  const IdentityInReview();
}

final class IdentityRejected extends IdentityDecision {
  const IdentityRejected(this.reason);

  final RejectionReason reason;
}

enum RejectionReason {
  /// The selfie didn't match the photo on the document.
  selfieMismatch,

  /// The document couldn't be read.
  documentUnclear,

  /// A reason this app doesn't know yet.
  other,
}
