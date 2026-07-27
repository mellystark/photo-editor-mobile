import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/models/editor_session.dart';
import '../features/editor/presentation/editor_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/projects/presentation/projects_page.dart';
import '../features/presets/presentation/presets_page.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/settings/application/settings_store.dart';
import '../features/settings/presentation/privacy_page.dart';
import '../features/settings/presentation/settings_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/launch',
  routes: [
    GoRoute(path: '/launch', builder: (context, state) => const _LaunchPage()),
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) {
        return const HomePage();
      },
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/privacy',
      name: 'privacy',
      builder: (context, state) => const PrivacyPage(),
    ),
    GoRoute(
      path: '/projects',
      name: 'projects',
      builder: (context, state) {
        return const ProjectsPage();
      },
    ),
    GoRoute(
      path: '/presets',
      name: 'presets',
      builder: (context, state) => const PresetsPage(),
    ),
    GoRoute(
      path: '/editor',
      name: 'editor',
      builder: (context, state) {
        final Object? extra = state.extra;

        debugPrint('Router editör extra türü: ${extra.runtimeType}');

        if (extra is! EditorSession) {
          return const _MissingPhotoPage();
        }

        return EditorPage(session: extra);
      },
    ),
  ],
);

class _LaunchPage extends StatefulWidget {
  const _LaunchPage();

  @override
  State<_LaunchPage> createState() => _LaunchPageState();
}

class _LaunchPageState extends State<_LaunchPage> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    final bool completed = await const SettingsStore().isOnboardingCompleted();
    if (!mounted) return;
    context.goNamed(completed ? 'home' : 'onboarding');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _MissingPhotoPage extends StatelessWidget {
  const _MissingPhotoPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fotoğraf bulunamadı')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.image_not_supported_outlined, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Düzenlenecek fotoğraf bilgisi bulunamadı.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  context.goNamed('home');
                },
                child: const Text('Ana ekrana dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
