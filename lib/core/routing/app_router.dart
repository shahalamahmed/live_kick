import 'package:go_router/go_router.dart';

import '../../domain/entities/match.dart';
import '../../features/admin/presentation/admin_screen.dart';
import '../../features/highlights/presentation/highlights_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/schedule/presentation/schedule_screen.dart';
import '../../features/stream/presentation/stream_screen.dart';
import '../../features/table/presentation/table_screen.dart';
import 'app_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/home',
  routes: <RouteBase>[
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: <RouteBase>[
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/schedule',
          builder: (context, state) => const ScheduleScreen(),
        ),
        GoRoute(
          path: '/highlights',
          builder: (context, state) => const HighlightsScreen(),
        ),
        GoRoute(
          path: '/table',
          builder: (context, state) => const TableScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/stream',
      builder: (context, state) => StreamScreen(match: state.extra! as Match),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminScreen(),
    ),
  ],
);
