import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/edit_profile_screen.dart';
import '../navigation/student_navigation_shell.dart';
import '../screens/verification_screen.dart';
import '../screens/login_screen.dart';
import '../services/auth_service.dart';
import '../services/local_learning_store.dart';

class AuthGate extends StatelessWidget {
  AuthGate({super.key, AuthService? service})
    : service = service ?? AuthService();

  final AuthService service;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: service.authStateChanges,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = authSnapshot.data;
        if (user == null) return const LoginScreen();
        if (!user.emailVerified) return VerificationScreen(service: service);

        return StreamBuilder<Map<String, dynamic>?>(
          stream: service.watchProfile(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (profileSnapshot.hasError) {
              return _CachedProfileGate(user: user, service: service);
            }
            final selectedClass = profileSnapshot.data?['selectedClass'];
            if (selectedClass is! int ||
                !const {8, 9, 10}.contains(selectedClass)) {
              return const EditProfileScreen(isOnboarding: true);
            }
            LocalLearningStore().cacheAccountProfile(profileSnapshot.data!);
            return StudentNavigationShell(
              selectedClass: selectedClass,
              displayName: user.displayName ?? 'Student',
            );
          },
        );
      },
    );
  }
}

class _CachedProfileGate extends StatelessWidget {
  const _CachedProfileGate({required this.user, required this.service});

  final User user;
  final AuthService service;

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>?>(
    future: LocalLearningStore().loadCachedAccountProfile(),
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final profile = snapshot.data;
      final selectedClass = profile?['selectedClass'];
      if (selectedClass is int && const {8, 9, 10}.contains(selectedClass)) {
        return StudentNavigationShell(
          selectedClass: selectedClass,
          displayName:
              profile?['displayName'] as String? ??
              user.displayName ??
              'Student',
        );
      }
      return _ProfileLoadError(onRetry: () => service.reloadUser());
    },
  );
}

class _ProfileLoadError extends StatelessWidget {
  const _ProfileLoadError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Vision Class')),
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Unable to load your profile.'),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
