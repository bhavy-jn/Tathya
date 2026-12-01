import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/shell/screens/app_shell_screen.dart';
import '../features/overview/screens/overview_screen.dart';
import '../features/investigation/screens/product_investigation_screen.dart';
import '../features/claim_gap/screens/claim_gap_screen.dart';
import '../features/ghost_market/screens/ghost_market_screen.dart';
import '../features/demand_ghost/screens/demand_ghost_screen.dart';
import '../features/demand_ghost/screens/demand_discovery_screen.dart';
import '../features/recommendation/screens/recommendation_screen.dart';
import '../features/history/screens/history_placeholder_screen.dart';
import '../features/settings/screens/settings_placeholder_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/overview',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return AppShellScreen(
          currentPath: state.uri.path,
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: '/overview',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: OverviewScreen(),
          ),
        ),
        GoRoute(
          path: '/investigation',
          pageBuilder: (context, state) => NoTransitionPage(
            child: ProductInvestigationScreen(
              initialQuery: state.uri.queryParameters['q'],
            ),
          ),
        ),
        GoRoute(
          path: '/claim-gap',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ClaimGapScreen(),
          ),
        ),
        GoRoute(
          path: '/ghost-market',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: GhostMarketScreen(),
          ),
        ),
        GoRoute(
          path: '/demand-ghost',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DemandGhostScreen(),
          ),
        ),
        GoRoute(
          path: '/demand-discovery',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DemandDiscoveryScreen(),
          ),
        ),
        GoRoute(
          path: '/recommendation',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: RecommendationScreen(),
          ),
        ),
        GoRoute(
          path: '/history',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HistoryScreen(),
          ),
        ),
        GoRoute(
          path: '/settings',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SettingsPlaceholderScreen(),
          ),
        ),
      ],
    ),
  ],
);
