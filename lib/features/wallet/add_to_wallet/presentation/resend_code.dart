import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/components.dart';

/// "Resend code", available [wait] after the last code was sent.
///
/// Give it a new key whenever a code is sent, by the person or after a wrong
/// code, and the wait starts again.
class ResendCode extends StatefulWidget {
  const ResendCode({super.key, required this.onResend});

  static const Duration wait = Duration(seconds: 30);

  final VoidCallback onResend;

  @override
  State<ResendCode> createState() => _ResendCodeState();
}

class _ResendCodeState extends State<ResendCode> {
  late int _secondsLeft = ResendCode.wait.inSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final waiting = _secondsLeft > 0;
    return WmButton(
      label: waiting
          ? 'Resend code in 0:${_secondsLeft.toString().padLeft(2, '0')}'
          : 'Resend code',
      variant: WmButtonVariant.text,
      onPressed: waiting ? null : widget.onResend,
    );
  }
}
