import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../domain/models/editor_session.dart';
import '../features/editor/presentation/editor_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/projects/presentation/projects_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) {
        return const HomePage();
      },
    ),
    GoRoute(
      path: '/projects',
      name: 'projects',
      builder: (context, state) {
        return const ProjectsPage();
      },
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
