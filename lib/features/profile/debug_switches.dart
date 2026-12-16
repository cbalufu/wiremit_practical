import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../../core/debug/debug_identity.dart';
import '../../core/debug/identity_check_mode.dart';
import '../../core/debug/identity_review_mode.dart';
import '../../core/debug/selfie_check_mode.dart';
import '../../core/debug/wallet_check_mode.dart';
import '../../core/fake_api/fake_api.dart';

/// Puts the fake API and the mocked identity checks into states that are hard
/// to reach by hand. Never built into a release.
class DebugSwitches extends ConsumerWidget {
  const DebugSwitches({super.key, required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Debug: fake API', style: text.titleMedium),
        const SizedBox(height: WmSpace.sm),
        WmSegmentedControl(
          options: const {
            FakeApiMode.normal: 'Normal',
            FakeApiMode.offline: 'Offline',
            FakeApiMode.noActivity: 'No activity',
          },
          selected: ref.watch(fakeApiModeProvider),
          onChanged: ref.read(fakeApiModeProvider.notifier).select,
        ),
        const SizedBox(height: WmSpace.sm),
        Text(
          'Pull down on Home to refresh with this setting, or reload to see '
          'a first launch.',
          style: text.bodySmall,
        ),
        const SizedBox(height: WmSpace.lg),
        WmButton(
          label: 'Reload Home',
          variant: WmButtonVariant.secondary,
          onPressed: onReload,
        ),
        const SizedBox(height: WmSpace.xl),
        Text('Debug: identity checks', style: text.titleMedium),
        const SizedBox(height: WmSpace.sm),
        WmSegmentedControl(
          options: const {
            IdentityCheckMode.pass: 'Pass',
            IdentityCheckMode.cornerCutOff: 'Corner cut off',
          },
          selected: ref.watch(identityCheckModeProvider),
          onChanged: ref.read(identityCheckModeProvider.notifier).select,
        ),
        const SizedBox(height: WmSpace.lg),
        WmSegmentedControl(
          options: const {
            SelfieCheckMode.pass: 'Selfie passes',
            SelfieCheckMode.timesOut: 'Times out',
            SelfieCheckMode.secondFace: 'Second face',
          },
          selected: ref.watch(selfieCheckModeProvider),
          onChanged: ref.read(selfieCheckModeProvider.notifier).select,
        ),
        const SizedBox(height: WmSpace.lg),
        WmSegmentedControl(
          options: const {
            IdentityReviewMode.verified: 'Review verifies',
            IdentityReviewMode.inReview: 'In review',
            IdentityReviewMode.rejected: 'Rejects',
          },
          selected: ref.watch(identityReviewModeProvider),
          onChanged: ref.read(identityReviewModeProvider.notifier).select,
        ),
        const SizedBox(height: WmSpace.lg),
        WmSegmentedControl(
          options: const {
            DebugIdentity.fromData: 'Status from data',
            DebugIdentity.verified: 'Verified',
          },
          selected: ref.watch(debugIdentityProvider),
          onChanged: ref.read(debugIdentityProvider.notifier).select,
        ),
        const SizedBox(height: WmSpace.sm),
        Text(
          'Verified unlocks the card without a verification. Reload Home to '
          'apply it.',
          style: text.bodySmall,
        ),
        const SizedBox(height: WmSpace.xl),
        Text('Debug: adding to the wallet', style: text.titleMedium),
        const SizedBox(height: WmSpace.sm),
        WmSegmentedControl(
          options: const {
            WalletCheckMode.normal: 'Normal',
            WalletCheckMode.notEligible: 'Not eligible',
          },
          selected: ref.watch(walletCheckModeProvider),
          onChanged: ref.read(walletCheckModeProvider.notifier).select,
        ),
      ],
    );
  }
}
