import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

import '../services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _service = AuthService();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_email.text.contains('@')) return;
    setState(() => _busy = true);
    try {
      await _service.sendPasswordReset(_email.text);
      if (mounted) {
        showVisionMessage(
          context,
          const SnackBar(content: Text('Password reset link sent.')),
        );
      }
    } catch (error) {
      if (mounted) {
        showVisionMessage(
          context,
          SnackBar(content: Text(readableAuthError(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reset Your Password')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email address',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _busy ? null : _send,
          child: Text(_busy ? 'Sending...' : 'Send Reset Link'),
        ),
      ],
    ),
  );
}
