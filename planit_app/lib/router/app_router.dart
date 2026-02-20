import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/sign_in_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/expense_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/chat_screen.dart';
import '../screens/add_task_screen.dart';
import '../screens/settings_screen.dart';
import '../widgets/bottom_nav_bar.dart';

final appRouter = GoRouter(
  initialLocation: '/sign-in',
  routes: [
    GoRoute(
      path: '/sign-in',
      builder: (context, state) => SignInScreen(
        onSignIn: () => context.go('/dashboard'),
      ),
    ),
    ShellRoute(
      builder: (context, state, child) => _ShellScaffold(child: child),
      routes: [
        GoRoute(path: '/dashboard', builder: (_, _) => const DashboardScreen()),
        GoRoute(path: '/calendar', builder: (_, _) => const CalendarScreen()),
        GoRoute(path: '/expense', builder: (_, _) => const ExpenseScreen()),
      ],
    ),
    GoRoute(
      path: '/chat',
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const ChatScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: child,
          );
        },
      ),
    ),
    GoRoute(
      path: '/add-task',
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const AddTaskScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: child,
          );
        },
      ),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => CustomTransitionPage(
        child: const SettingsScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: child,
          );
        },
      ),
    ),
  ],
);

class _ShellScaffold extends StatelessWidget {
  final Widget child;
  const _ShellScaffold({required this.child});

  int _currentIndex(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    // Map tab paths to bottom nav indices (skipping index 2 which is Add Task)
    final navIndices = {'/dashboard': 0, '/calendar': 1, '/expense': 4};
    return navIndices[loc] ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final isHome = _currentIndex(context) == 0;

    return PopScope(
      canPop: isHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go('/dashboard');
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            child,
            // Bottom nav
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AppBottomNavBar(
                currentIndex: _currentIndex(context),
                onTap: (i) {
                  // Index 2 = center Add Task → push overlay
                  if (i == 2) {
                    context.push('/add-task');
                    return;
                  }
                  // Index 3 = Chat → push full-screen
                  if (i == 3) {
                    context.push('/chat');
                    return;
                  }
                  // Map nav index to tab path
                  const indexToPath = {
                    0: '/dashboard',
                    1: '/calendar',
                    4: '/expense',
                  };
                  final path = indexToPath[i];
                  if (path != null) context.go(path);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
