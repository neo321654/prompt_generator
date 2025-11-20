import 'package:go_router/go_router.dart';
import '../screens/prompt_screen.dart';
import '../screens/result_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const PromptScreen()),
    GoRoute(path: '/result', builder: (context, state) => const ResultScreen()),
  ],
);
