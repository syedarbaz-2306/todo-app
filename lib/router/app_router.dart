import 'package:go_router/go_router.dart';
import 'package:my_app/features/auth/presentation/pages/register_page.dart';
import 'package:my_app/features/tasks/presentation/pages/tasks_page.dart';
import '../features/auth/presentation/pages/login_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/tasks',
      builder: (context, state) => TasksPage()
    ),
  ],
);

// chandan@herody.in
// raj@herody.in
// swaroop@herody.in
