import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

class RegisteredClassGuard extends StatelessWidget {
  const RegisteredClassGuard({
    super.key,
    required this.requiredClass,
    required this.child,
    this.service,
  });

  final int requiredClass;
  final Widget child;
  final AuthService? service;

  @override
  Widget build(BuildContext context) {
    final authService = service ?? AuthService();
    final user = authService.currentUser;
    if (user == null || !const {8, 9, 10}.contains(requiredClass)) {
      return const _AccessDeniedScreen();
    }

    return FutureBuilder<Map<String, dynamic>?>(
      future: authService.loadProfile(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final registeredClass = snapshot.data?['selectedClass'];
        if (snapshot.hasError || registeredClass != requiredClass) {
          return const _AccessDeniedScreen();
        }
        return child;
      },
    );
  }
}

class _AccessDeniedScreen extends StatelessWidget {
  const _AccessDeniedScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Class Access Restricted')),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline_rounded, size: 48),
            const SizedBox(height: 16),
            const Text(
              'This content is not available for your registered class.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    ),
  );
}
