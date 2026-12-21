import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/engine/enums.dart';
import '../features/decoration/presentation/makeover_screen.dart';
import '../features/facilities/presentation/facility_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/hotel_map/presentation/hotel_map_screen.dart';
import '../features/laundry/presentation/laundry_screen.dart';
import '../features/luggage/presentation/luggage_screen.dart';
import '../features/maintenance/presentation/maintenance_screen.dart';
import '../features/missions/domain/hotel_mission.dart';
import '../features/missions/presentation/missions_screen.dart';
import '../features/modes/presentation/roleplay_screen.dart';
import '../features/progression/presentation/properties_screen.dart';
import '../features/progression/presentation/upgrades_screen.dart';
import '../features/reception/presentation/lobby_screen.dart';
import '../features/restaurant/presentation/restaurant_screen.dart';
import '../features/room_service/presentation/room_service_screen.dart';
import '../features/rooms/presentation/floors_screen.dart';
import '../features/rooms/presentation/room_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/staff/presentation/staff_screen.dart';
import '../ui/shell/game_shell.dart';
import '../ui/widgets/feedback_layer.dart';

/// Soft storybook page turn: fade + gentle zoom.
Page<void> _page(GoRouterState s, Widget child) => CustomTransitionPage<void>(
  key: s.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 320),
  transitionsBuilder: (context, a, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
    child: ScaleTransition(
      scale: Tween(
        begin: .97,
        end: 1.0,
      ).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
      child: child,
    ),
  ),
);

GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/', pageBuilder: (c, s) => _page(s, const HomeScreen())),
    GoRoute(
      path: '/map',
      pageBuilder: (c, s) => _page(s, const HotelMapScreen()),
    ),
    GoRoute(
      path: '/missions',
      pageBuilder: (c, s) => _page(s, const MissionsScreen()),
    ),
    GoRoute(
      path: '/story',
      pageBuilder: (c, s) =>
          _page(s, const MissionsScreen(kind: MissionKind.story)),
    ),
    GoRoute(
      path: '/challenge',
      pageBuilder: (c, s) =>
          _page(s, const MissionsScreen(kind: MissionKind.challenge)),
    ),
    GoRoute(
      path: '/roleplay',
      pageBuilder: (c, s) => _page(s, const RoleplayScreen()),
    ),
    GoRoute(
      path: '/makeover',
      pageBuilder: (c, s) =>
          _page(s, MakeoverScreen(area: s.uri.queryParameters['area'])),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (c, s) => _page(s, const SettingsScreen()),
    ),
    ShellRoute(
      builder: (context, state, child) =>
          GameShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: '/hotel/lobby',
          pageBuilder: (c, s) =>
              _page(s, LobbyScreen(guestId: s.uri.queryParameters['guest'])),
        ),
        GoRoute(
          path: '/hotel/floors',
          pageBuilder: (c, s) => _page(
            s,
            FloorsScreen(
              key: ValueKey(s.uri.queryParameters['floor']),
              floor: int.tryParse(s.uri.queryParameters['floor'] ?? ''),
            ),
          ),
        ),
        GoRoute(
          path: '/hotel/room/:roomId',
          pageBuilder: (c, s) =>
              _page(s, RoomScreen(roomId: s.pathParameters['roomId']!)),
        ),
        GoRoute(
          path: '/hotel/luggage',
          pageBuilder: (c, s) => _page(s, const LuggageScreen()),
        ),
        GoRoute(
          path: '/hotel/room-service',
          pageBuilder: (c, s) => _page(s, const RoomServiceScreen()),
        ),
        GoRoute(
          path: '/hotel/restaurant',
          pageBuilder: (c, s) =>
              _page(s, RestaurantScreen(cook: s.uri.queryParameters['cook'])),
        ),
        GoRoute(
          path: '/hotel/facility/:facilityId',
          pageBuilder: (c, s) {
            final f =
                FacilityId.values
                    .where((e) => e.name == s.pathParameters['facilityId'])
                    .firstOrNull ??
                FacilityId.lobby;
            if (f == FacilityId.laundry) return _page(s, const LaundryScreen());
            if (f == FacilityId.workshop) {
              return _page(s, const MaintenanceScreen());
            }
            return _page(s, FacilityScreen(key: ValueKey(f), facility: f));
          },
        ),
        GoRoute(
          path: '/hotel/laundry',
          pageBuilder: (c, s) => _page(s, const LaundryScreen()),
        ),
        GoRoute(
          path: '/hotel/maintenance',
          pageBuilder: (c, s) => _page(
            s,
            MaintenanceScreen(issueId: s.uri.queryParameters['issue']),
          ),
        ),
        GoRoute(
          path: '/hotel/staff',
          pageBuilder: (c, s) => _page(s, const StaffScreen()),
        ),
        GoRoute(
          path: '/hotel/upgrades',
          pageBuilder: (c, s) => _page(s, const UpgradesScreen()),
        ),
        GoRoute(
          path: '/hotel/properties',
          pageBuilder: (c, s) => _page(s, const PropertiesScreen()),
        ),
      ],
    ),
  ],
);
