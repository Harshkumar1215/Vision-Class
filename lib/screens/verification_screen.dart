import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key, required this.service});
  final AuthService service;

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  int _cooldown = 0;
  Timer? _timer;
  bool _checking = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    setState(() => _checking = true);
    await widget.service.reloadUser();
    if (mounted) setState(() => _checking = false);
  }

  Future<void> _resend() async {
    await widget.service.resendVerification();
    setState(() => _cooldown = 60);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _cooldown <= 1) {
        timer.cancel();
        if (mounted) setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Verify Your Email')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Icon(Icons.mark_email_unread, size: 96),
        const SizedBox(height: 24),
        Text(
          'Verification email sent to\n${widget.service.currentUser?.email ?? ''}',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _checking ? null : _check,
          child: Text(_checking ? 'Checking...' : 'Check Verification Status'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _cooldown == 0 ? _resend : null,
          child: Text(
            _cooldown == 0
                ? 'Resend Verification Email'
                : 'Resend in ${_cooldown}s',
          ),
        ),
        TextButton(
          onPressed: widget.service.logout,
          child: const Text('Use another account'),
        ),
      ],
    ),
  );
}
