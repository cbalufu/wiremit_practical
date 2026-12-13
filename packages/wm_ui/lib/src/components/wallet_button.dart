import 'package:material_ui/material_ui.dart';

import '../../tokens.dart';

enum WmWallet {
  apple('Apple Wallet'),
  google('Google Wallet');

  const WmWallet(this.label);

  final String label;

  /// The wallet that belongs to the current platform.
  static WmWallet of(BuildContext context) =>
      Theme.of(context).platform == TargetPlatform.iOS ? apple : google;
}

/// "Add to Apple Wallet" or "Add to Google Wallet".
///
/// A null [onPressed] shows the locked state: still visible, so people can
/// find the feature, but disabled and marked with a lock.
///
/// The icon is neutral. Apple and Google both require their own artwork here,
/// so it must be replaced with the official assets before release.
class WmWalletButton extends StatelessWidget {
  const WmWalletButton({
    super.key,
    required this.wallet,
    required this.onPressed,
  });

  final WmWallet wallet;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final locked = onPressed == null;
    final foreground = locked ? c.onDisabled : Colors.white;

    return Semantics(
      hint: locked ? 'Locked' : null,
      child: TextButton(
        onPressed: onPressed,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(double.infinity, WmSize.button),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: WmSpace.xl, vertical: WmSpace.md),
          ),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: const WidgetStatePropertyAll(WmType.button),
          foregroundColor: WidgetStatePropertyAll(foreground),
          backgroundColor: WidgetStatePropertyAll(
            locked ? c.disabled : Colors.black,
          ),
          overlayColor: const WidgetStatePropertyAll(Colors.white24),
          side: WidgetStateProperty.resolveWith((states) {
            if (locked) return BorderSide.none;
            final focused = states.contains(WidgetState.focused);
            // Black on a near-black screen needs an edge to be seen.
            return BorderSide(
              color: focused ? c.primary : c.outline,
              width: focused ? 2 : 1,
            );
          }),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(locked ? Icons.lock_outline : Icons.wallet_outlined, size: 20),
            const SizedBox(width: WmSpace.sm),
            Flexible(
              child: Text(
                'Add to ${wallet.label}',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
