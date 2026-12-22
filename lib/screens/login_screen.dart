import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

import '../services/auth_service.dart';
import 'vision_auth_gui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _confirm = TextEditingController();
  final _service = AuthService();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisionAuthGUI(
      initialPage: AuthPage.login,
      emailController: _email,
      passwordController: _password,
      nameController: _name,
      confirmController: _confirm,
      onLogin: () async {
        final email = _email.text.trim();
        final password = _password.text;

        if (email.isEmpty || !email.contains('@')) {
          showVisionMessage(
            context,
            const SnackBar(
              content: Text('Please enter a valid email address.'),
            ),
          );
          return;
        }
        if (password.isEmpty) {
          showVisionMessage(
            context,
            const SnackBar(content: Text('Please enter your password.')),
          );
          return;
        }

        try {
          await _service.login(email, password);
        } catch (error) {
          if (mounted) {
            showVisionMessage(
              context,
              SnackBar(content: Text(readableAuthError(error))),
            );
          }
        }
      },
      onGoogleLogin: () async {
        try {
          await _service.signInWithGoogle();
        } catch (error) {
          if (mounted) {
            showVisionMessage(
              context,
              SnackBar(content: Text(readableAuthError(error))),
            );
          }
        }
      },
      onSignup: (selectedClass) async {
        final email = _email.text.trim();
        final password = _password.text;

        if (_name.text.trim().length < 2) {
          showVisionMessage(
            context,
            const SnackBar(content: Text('Please enter your full name.')),
          );
          return;
        }

        if (email.isEmpty || !email.contains('@')) {
          showVisionMessage(
            context,
            const SnackBar(
              content: Text('Please enter a valid email address.'),
            ),
          );
          return;
        }
        if (password.isEmpty || password.length < 6) {
          showVisionMessage(
            context,
            const SnackBar(
              content: Text('Password must be at least 6 characters.'),
            ),
          );
          return;
        }
        if (_confirm.text != password) {
          showVisionMessage(
            context,
            const SnackBar(content: Text('Passwords do not match.')),
          );
          return;
        }

        try {
          await _service.register(
            name: _name.text.trim(),
            email: email,
            password: password,
            selectedClass: selectedClass,
          );
        } catch (error) {
          if (mounted) {
            showVisionMessage(
              context,
              SnackBar(content: Text(readableAuthError(error))),
            );
          }
        }
      },
      onResetPassword: () => Navigator.pushNamed(context, '/forgot-password'),
    );
  }
}
