import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_spacing.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _service = AuthService();
  bool _accepted = false;
  bool _busy = false;
  bool _hidePass = true;
  bool _hideConfirm = true;
  int? _selectedClass;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate() ||
        !_accepted ||
        _selectedClass == null) {
      if (!_accepted) {
        showVisionMessage(
          context,
          const SnackBar(content: Text('Accept the Terms and Privacy Policy.')),
        );
      }
      if (_selectedClass == null) {
        showVisionMessage(
          context,
          const SnackBar(content: Text('Select Class 8, 9, or 10.')),
        );
      }
      return;
    }
    setState(() => _busy = true);
    try {
      await _service.register(
        name: _name.text,
        email: _email.text,
        password: _password.text,
        selectedClass: _selectedClass!,
      );
      if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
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
    appBar: AppBar(title: const Text('Create Your Account')),
    body: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(VisionSpacing.screen),
        children: [
          Container(
            padding: const EdgeInsets.all(VisionSpacing.card),
            decoration: BoxDecoration(
              gradient: VisionColors.premiumGradient,
              borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start Learning Today',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: VisionColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Create your free student account for Bihar Board Class 8th, 9th & 10th.',
                        style: TextStyle(
                          color: VisionColors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.person_add_alt_1_rounded,
                  size: 44,
                  color: VisionColors.goldenYellow,
                ),
              ],
            ),
          ),
          const SizedBox(height: VisionSpacing.section),
          _field(
            _name,
            'Full Name',
            'Rahul Kumar',
            Icons.person_outlined,
            (v) => v == null || v.trim().length < 2
                ? 'Enter your full name.'
                : null,
          ),
          _field(
            _email,
            'Email Address',
            'student@example.com',
            Icons.email_outlined,
            (v) =>
                v == null || !v.contains('@') ? 'Enter a valid email.' : null,
            type: TextInputType.emailAddress,
          ),
          _field(
            _password,
            'Password',
            '••••••••',
            Icons.lock_outlined,
            (v) =>
                v == null || v.length < 6 ? 'Use at least 6 characters.' : null,
            hidden: _hidePass,
            onToggle: () => setState(() => _hidePass = !_hidePass),
          ),
          _field(
            _confirm,
            'Confirm Password',
            '••••••••',
            Icons.lock_reset_outlined,
            (v) => v != _password.text ? 'Passwords do not match.' : null,
            hidden: _hideConfirm,
            onToggle: () => setState(() => _hideConfirm = !_hideConfirm),
          ),
          DropdownButtonFormField<int>(
            initialValue: _selectedClass,
            decoration: const InputDecoration(
              labelText: 'Registered Class',
              prefixIcon: Icon(Icons.school_outlined),
            ),
            items: const [
              DropdownMenuItem(value: 8, child: Text('Class 8')),
              DropdownMenuItem(value: 9, child: Text('Class 9')),
              DropdownMenuItem(value: 10, child: Text('Class 10')),
            ],
            onChanged: (value) => setState(() => _selectedClass = value),
            validator: (value) => value == null ? 'Select your class.' : null,
          ),
          const SizedBox(height: VisionSpacing.item),
          CheckboxListTile(
            value: _accepted,
            onChanged: (value) => setState(() => _accepted = value ?? false),
            title: const Text(
              'I accept the Terms of Service & Privacy Policy',
              style: TextStyle(fontSize: 13),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: VisionSpacing.small),
          ElevatedButton(
            onPressed: _busy ? null : _submit,
            child: Text(_busy ? 'Creating Account...' : 'Create Free Account'),
          ),
          const SizedBox(height: VisionSpacing.item),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Already have an account?'),
              TextButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('Login'),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon,
    String? Function(String?) validator, {
    bool hidden = false,
    VoidCallback? onToggle,
    TextInputType? type,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: VisionSpacing.item),
    child: TextFormField(
      controller: controller,
      obscureText: hidden,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: onToggle != null
            ? IconButton(
                onPressed: onToggle,
                icon: Icon(
                  hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,
      ),
      validator: validator,
    ),
  );
}
