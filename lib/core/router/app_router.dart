import 'package:go_router/go_router.dart';
import '../../features/onboarding/presentation/pages/onboarding_pages.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/scan/presentation/pages/scan_page.dart';
import '../../features/analysis/presentation/pages/analysis_pages.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/batch/presentation/pages/batch_page.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/home', builder: (_, __) => const HomePage()),
    GoRoute(path: '/scan', builder: (_, __) => const ScanPage()),
    GoRoute(path: '/analysis', builder: (_, __) => const AnalysisProgressPage()),
    GoRoute(path: '/result', builder: (_, __) => const AnalysisResultPage()),
    GoRoute(path: '/history', builder: (_, __) => const HistoryPage()),
    GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
    GoRoute(path: '/batch', builder: (_, __) => const BatchPage()),
  ],
);
