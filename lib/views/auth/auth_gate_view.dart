import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import 'login_view.dart';
import '../home/home_shell_view.dart';

class AuthGateView extends StatelessWidget {
  const AuthGateView({super.key});

  @override
  Widget build(BuildContext context) {
    final dependencies = AppScope.of(context);
    final authController = dependencies.authController;

    if (!authController.isFirebaseReady) {
      return _FirebaseUnavailableView(
        message: authController.firebaseUnavailableMessage ??
            'Firebase chua duoc cau hinh.',
      );
    }

    return StreamBuilder<User?>(
      stream: authController.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const HomeShellView();
        }

        return LoginView(authController: authController);
      },
    );
  }
}

class _FirebaseUnavailableView extends StatelessWidget {
  const _FirebaseUnavailableView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 56,
                    color: Color(0xFFB42318),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Firebase chua san sang',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Project nay da duoc nang cap theo huong MVC + Firebase. '
                    'De su dung du day, hay kiem tra cau hinh Firebase cho nen tang dang chay.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
