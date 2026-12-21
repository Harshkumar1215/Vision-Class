import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/auth_service.dart';
import '../navigation/admin_navigation_shell.dart';

class TeacherLoginScreen extends StatefulWidget {
  const TeacherLoginScreen({super.key});
  @override
  State<TeacherLoginScreen> createState() => _TeacherLoginScreenState();
}

class _TeacherLoginScreenState extends State<TeacherLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _service = AuthService();
  bool _busy = false;
  bool _hidden = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _busy = true);
    try {
      await _service.login(_email.text, _password.text);
      final user = _service.currentUser!;
      if (!await _service.isTeacher(user.uid)) {
        await _service.logout();
        throw StateError('This account is not authorized as a teacher.');
      }
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const AdminNavigationShell()),
          (_) => false,
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is StateError ? error.message : readableAuthError(error),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Teacher / Admin Portal')),
    body: VisionScreenBody(
      children: [
        Container(
          padding: const EdgeInsets.all(VisionSpacing.card),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [VisionColors.deepNavy, VisionColors.purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
            boxShadow: [
              BoxShadow(
                color: VisionColors.deepNavy.withValues(alpha: 0.15),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Educator Sign In',
                      style: TextStyle(
                        color: VisionColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Authorized access for teachers and administrators to create exams and manage question banks.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.admin_panel_settings_rounded,
                size: 48,
                color: VisionColors.goldenYellow,
              ),
            ],
          ),
        ),
        const SizedBox(height: VisionSpacing.section),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Teacher Email',
            hintText: 'teacher@visionclass.com',
            prefixIcon: Icon(Icons.email_outlined),
          ),
        ),
        const SizedBox(height: VisionSpacing.item),
        TextFormField(
          controller: _password,
          obscureText: _hidden,
          decoration: InputDecoration(
            labelText: 'Password',
            hintText: '••••••••',
            prefixIcon: const Icon(Icons.lock_outlined),
            suffixIcon: IconButton(
              onPressed: () => setState(() => _hidden = !_hidden),
              icon: Icon(
                _hidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
        const SizedBox(height: VisionSpacing.section),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: VisionColors.deepNavy,
          ),
          onPressed: _busy ? null : _login,
          child: Text(_busy ? 'Verifying Authorization...' : 'Teacher Login'),
        ),
        const SizedBox(height: VisionSpacing.item),
        const Center(
          child: Text(
            'Public registration is not available for teacher accounts.',
            style: TextStyle(color: VisionColors.secondaryText, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );
}
