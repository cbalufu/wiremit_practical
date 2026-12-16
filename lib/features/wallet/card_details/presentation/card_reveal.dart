import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/card_secrets.dart';

/// The card details on show, or null while hidden.
///
/// Starts hidden on every launch. Once shown, the details hide again after
/// [showFor], so a phone left on a table doesn't keep them on screen.
class CardReveal extends Notifier<CardSecrets?> {
  static const Duration showFor = Duration(seconds: 30);

  Timer? _timer;

  @override
  CardSecrets? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  /// Call only after the person has proved it's them.
  void show(CardSecrets secrets) {
    _timer?.cancel();
    _timer = Timer(showFor, hide);
    state = secrets;
  }

  void hide() {
    _timer?.cancel();
    _timer = null;
    state = null;
  }
}

final cardRevealProvider = NotifierProvider<CardReveal, CardSecrets?>(
  CardReveal.new,
);
