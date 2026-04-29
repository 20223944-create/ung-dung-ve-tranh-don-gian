import 'package:flutter/material.dart';

import 'core/app_dependencies.dart';
import 'core/app_scope.dart';
import 'core/theme/app_theme.dart';
import 'views/auth/auth_gate_view.dart';

class ArtStudioBootstrapApp extends StatefulWidget {
  const ArtStudioBootstrapApp({super.key});

  @override
  State<ArtStudioBootstrapApp> createState() => _ArtStudioBootstrapAppState();
}

class _ArtStudioBootstrapAppState extends State<ArtStudioBootstrapApp> {
  late Future<AppDependencies> _dependenciesFuture;

  @override
  void initState() {
    super.initState();
    _dependenciesFuture = AppDependencies.create();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppDependencies>(
      future: _dependenciesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Art Studio MVC',
            theme: AppTheme.light(),
            home: const _StartupLoadingView(),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Art Studio MVC',
            theme: AppTheme.light(),
            home: _StartupErrorView(
              onRetry: () {
                setState(() {
                  _dependenciesFuture = AppDependencies.create();
                });
              },
            ),
          );
        }

        return AppScope(
          dependencies: snapshot.data!,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Art Studio MVC',
            theme: AppTheme.light(),
            home: const AuthGateView(),
          ),
        );
      },
    );
  }
}

class _StartupLoadingView extends StatelessWidget {
  const _StartupLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Dang khoi tao he thong...'),
          ],
        ),
      ),
    );
  }
}

class _StartupErrorView extends StatelessWidget {
  const _StartupErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 56,
                color: Color(0xFFB42318),
              ),
              const SizedBox(height: 16),
              const Text(
                'Khong the khoi tao ung dung',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Hay thu lai sau khi kiem tra cau hinh Firebase va bo nho thiet bi.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Thu lai'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
