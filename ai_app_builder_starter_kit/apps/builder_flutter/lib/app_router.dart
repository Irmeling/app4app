import 'package:go_router/go_router.dart';
import 'features/prompt/home_prompt_screen.dart';
import 'features/repo/repo_setup_screen.dart';
import 'features/publish/publish_ci_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomePromptScreen()),
    GoRoute(path: '/repo', builder: (_, s) => RepoSetupScreen(projectId: (s.uri.queryParameters['projectId'] ?? 'p1'))),
    GoRoute(path: '/publish', builder: (_, s) => PublishCIScreen(owner: s.uri.queryParameters['owner'] ?? 'OWNER', repo: s.uri.queryParameters['repo'] ?? 'REPO')),
  ],
);
