import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';
import 'package:wm_ui/tokens.dart';

import '../../../../core/formatters/dates.dart';
import '../domain/identity_decision.dart';
import '../domain/identity_evidence.dart';
import 'submit_identity_state.dart';
import 'submit_identity_view_model.dart';

/// Step 3 of 3: check what will be sent, send it, and see the decision.
class ReviewIdentityScreen extends ConsumerWidget {
  const ReviewIdentityScreen({
    super.key,
    required this.evidence,
    required this.onStartAgain,
    required this.onFinished,
  });

  final IdentityEvidence evidence;

  /// Back to the document, for new photos.
  final VoidCallback onStartAgain;

  /// Leaves the flow. Home loads again to show the new status.
  final VoidCallback onFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(submitIdentityViewModelProvider);
    final viewModel = ref.read(submitIdentityViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Verify identity')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            WmSpace.screen,
            WmSpace.sm,
            WmSpace.screen,
            WmSpace.xl,
          ),
          child: switch (state) {
            SubmitReady() || SubmitSending() => _Review(
              evidence: evidence,
              sending: state is SubmitSending,
              offline: state is SubmitReady && state.offline,
              onSend: () => viewModel.submit(evidence),
              onStartAgain: onStartAgain,
            ),
            SubmitDecided(:final decision, :final triesLeft, :final retryAt) =>
              _Decision(
                decision: decision,
                triesLeft: triesLeft,
                retryAt: retryAt,
                onStartAgain: onStartAgain,
                onFinished: onFinished,
              ),
            SubmitCoolingDown(:final until) => WmMessageState(
              icon: Icons.timer_outlined,
              tone: WmTone.warning,
              title: 'Too many tries',
              message:
                  'For your security, you can send your details again at '
                  '${formatTime(until)}.',
              actionLabel: 'Back to home',
              onAction: onFinished,
            ),
            SubmitDailyCap(:final until) => WmMessageState(
              icon: Icons.lock_clock_outlined,
              tone: WmTone.error,
              title: 'Try again tomorrow',
              message:
                  'You\'ve reached today\'s limit for verifying. You can try '
                  'again at ${formatTime(until)} tomorrow, or contact '
                  'support.',
              actionLabel: 'Back to home',
              onAction: onFinished,
            ),
          },
        ),
      ),
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({
    required this.evidence,
    required this.sending,
    required this.offline,
    required this.onSend,
    required this.onStartAgain,
  });

  final IdentityEvidence evidence;
  final bool sending;
  final bool offline;
  final VoidCallback onSend;
  final VoidCallback onStartAgain;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WmStepIndicator(current: 3, total: 3, label: 'Review'),
        const SizedBox(height: WmSpace.lg),
        Semantics(
          header: true,
          child: Text(
            'Check and send',
            style: WmType.title.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: WmSpace.xs),
        Text(
          'We\'ll use these only to check it\'s you.',
          style: WmType.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: WmSpace.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Evidence(
                label: evidence.documentName,
                child: evidence.documentIsImage
                    ? _Picture(
                        evidence.document,
                        'Your ${evidence.documentName}',
                      )
                    : Icon(
                        Icons.picture_as_pdf_outlined,
                        size: 48,
                        color: c.textSecondary,
                        semanticLabel: 'Your ${evidence.documentName}, a PDF',
                      ),
              ),
            ),
            const SizedBox(width: WmSpace.md),
            Expanded(
              child: _Evidence(
                label: 'Selfie',
                child: _Picture(evidence.selfie, 'Your selfie'),
              ),
            ),
          ],
        ),
        const SizedBox(height: WmSpace.lg),
        if (offline) ...[
          Semantics(
            liveRegion: true,
            child: const WmBanner(
              icon: Icons.cloud_off_outlined,
              tone: WmTone.error,
              message:
                  'We couldn\'t send your details. Check your connection and '
                  'try again.',
            ),
          ),
          const SizedBox(height: WmSpace.lg),
        ],
        WmButton(
          label: 'Send for review',
          loading: sending,
          onPressed: sending ? null : onSend,
        ),
        const SizedBox(height: WmSpace.sm),
        WmButton(
          label: 'Start again',
          variant: WmButtonVariant.secondary,
          onPressed: sending ? null : onStartAgain,
        ),
      ],
    );
  }
}

class _Evidence extends StatelessWidget {
  const _Evidence({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: WmRadius.card,
          child: ColoredBox(
            color: c.surfaceMuted,
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Center(child: child),
            ),
          ),
        ),
        const SizedBox(height: WmSpace.xs),
        Text(label, style: WmType.caption.copyWith(color: c.textSecondary)),
      ],
    );
  }
}

class _Picture extends StatelessWidget {
  const _Picture(this.bytes, this.label);

  final Uint8List bytes;
  final String label;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: Image.memory(
      bytes,
      fit: BoxFit.cover,
      // Small on screen, so a small decode saves memory.
      cacheWidth: 540,
      semanticLabel: label,
      errorBuilder: (_, _, _) => Icon(
        Icons.broken_image_outlined,
        color: context.wmColors.textSecondary,
      ),
    ),
  );
}

class _Decision extends StatelessWidget {
  const _Decision({
    required this.decision,
    required this.triesLeft,
    required this.retryAt,
    required this.onStartAgain,
    required this.onFinished,
  });

  final IdentityDecision decision;
  final int? triesLeft;
  final DateTime? retryAt;
  final VoidCallback onStartAgain;
  final VoidCallback onFinished;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: switch (decision) {
      IdentityVerified() => WmMessageState(
        icon: Icons.verified_user_outlined,
        tone: WmTone.success,
        title: 'You\'re verified',
        message:
            'Your card is unlocked. You can see its details and add it to '
            'your phone\'s wallet.',
        actionLabel: 'Done',
        onAction: onFinished,
      ),
      IdentityInReview() => WmMessageState(
        icon: Icons.hourglass_top_outlined,
        title: 'We\'re checking your details',
        message:
            'This usually takes a few minutes. Home shows when it\'s done, '
            'and your card unlocks then.',
        actionLabel: 'Done',
        onAction: onFinished,
      ),
      IdentityRejected(:final reason) => WmMessageState(
        icon: Icons.gpp_maybe_outlined,
        tone: WmTone.warning,
        title: 'We couldn\'t verify you',
        message: switch (retryAt) {
          final at? =>
            '${reason.advice} For your security, you can try again at '
                '${formatTime(at)}.',
          null =>
            '${reason.advice} You have $triesLeft '
                '${triesLeft == 1 ? 'try' : 'tries'} left.',
        },
        actionLabel: retryAt == null ? 'Try again' : 'Back to home',
        onAction: retryAt == null ? onStartAgain : onFinished,
      ),
    },
  );
}

extension on RejectionReason {
  String get advice => switch (this) {
    RejectionReason.selfieMismatch =>
      'Your selfie didn\'t match the photo on your document. Use your own '
          'document, and take the selfie in good light.',
    RejectionReason.documentUnclear =>
      'We couldn\'t read your document. Photograph it flat, without glare, '
          'with every word sharp.',
    RejectionReason.other =>
      'Something didn\'t check out. Please take your photos again.',
  };
}
