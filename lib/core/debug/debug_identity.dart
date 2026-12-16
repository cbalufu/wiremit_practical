import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the identity status comes from. Only debug builds can change it, so
/// the wallet can be shown without finishing a verification first.
enum DebugIdentity { fromData, verified }

class DebugIdentitySetting extends Notifier<DebugIdentity> {
  @override
  DebugIdentity build() => DebugIdentity.fromData;

  void select(DebugIdentity value) {
    if (kDebugMode) state = value;
  }
}

final debugIdentityProvider =
    NotifierProvider<DebugIdentitySetting, DebugIdentity>(
      DebugIdentitySetting.new,
    );
