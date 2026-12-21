// Renders every screen at phone / 16:9 / tablet sizes into build/screens.
// Run: flutter test tool/screenshot_screens_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_management_game/app/app.dart';
import 'package:hotel_management_game/app/game_controller.dart';
import 'package:hotel_management_game/core/engine/enums.dart';
import 'package:hotel_management_game/features/hotel_world/domain/game_engine.dart';
import 'package:hotel_management_game/features/missions/data/mission_catalog.dart';
import 'package:hotel_management_game/features/missions/domain/hotel_mission.dart';
import 'package:hotel_management_game/features/rooms/domain/room_state_manager.dart';
import 'package:hotel_management_game/ui/widgets/art_widgets.dart';

import '../test/support/bot.dart';

Future<void> loadFonts() async {
  final dir =
      '${Platform.environment['FLUTTER_ROOT'] ?? '/Users/pranjalsingh/Development/flutter'}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final f in [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
  ]) {
    final bytes = File('$dir/$f').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

bool _isDescendant(RenderObject child, RenderObject ancestor) {
  RenderObject? n = child;
  while (n != null) {
    if (identical(n, ancestor)) return true;
    n = n.parent;
  }
  return false;
}

HotelMission firstWith(ObjectiveType t) =>
    campaignMissions.firstWhere((m) => m.objectives.any((o) => o.type == t));

void main() {
  final sizes = {
    'phone': const Size(780, 360),
    'hd': const Size(1280, 720),
    'tablet': const Size(1024, 768),
  };

  testWidgets('screens', (tester) async {
    await tester.runAsync(loadFonts);
    final e = GameEngine.newGame(seed: 3);
    final bot = Bot(e);
    for (final m in campaignMissions.take(72)) {
      e.startMission(m.missionId);
      bot.playActive();
    }

    final only = Platform.environment['ONLY'];
    final scenarios = <String, (String, void Function())>{
      'home': ('/', () {}),
      'map': ('/map', () {}),
      'missions': ('/missions', () {}),
      'story': ('/story', () {}),
      'lobby': (
        '/hotel/lobby',
        () {
          e.startMission(firstWith(ObjectiveType.checkIn).missionId);
          final g = e.hotel.arrivalsQueue.first;
          e.greet(g.guestId);
        },
      ),
      'lobby_key': (
        '/hotel/lobby',
        () {
          e.abandonMission();
          e.inviteGuest();
          final g = e.hotel.arrivalsQueue.first;
          e.greet(g.guestId);
          final res = e.hotel.reservation(g.reservationId)!;
          final r = const RoomAvailabilityValidator().bestRoom(
            e.hotel.rooms,
            res,
          );
          if (r != null) e.assignRoom(g.guestId, r.roomId);
        },
      ),
      'floors': (
        '/hotel/floors',
        () => e.startMission(firstWith(ObjectiveType.cleanRoom).missionId),
      ),
      'room_dirty': (
        '',
        () => e.startMission(firstWith(ObjectiveType.cleanRoom).missionId),
      ),
      'luggage': (
        '/hotel/luggage',
        () {
          e.startMission(firstWith(ObjectiveType.luggage).missionId);
          for (final g in e.hotel.arrivalsQueue.toList()) {
            final res = e.hotel.reservation(g.reservationId);
            final r = res == null
                ? null
                : const RoomAvailabilityValidator().bestRoom(
                    e.hotel.rooms,
                    res,
                  );
            if (r == null) continue;
            e.greet(g.guestId);
            e.assignRoom(g.guestId, r.roomId);
            e.giveKey(g.guestId, r.roomId);
          }
          final bag = GameEngine.luggage.waitingBags(e.hotel).firstOrNull;
          if (bag != null) e.loadLuggage(bag.luggageId);
        },
      ),
      'room_service': (
        '/hotel/room-service',
        () {
          e.startMission(firstWith(ObjectiveType.roomService).missionId);
          e.loadItem(ItemType.water);
        },
      ),
      'restaurant': (
        '/hotel/restaurant',
        () {
          e.startMission(firstWith(ObjectiveType.serve).missionId);
          e.startCooking(ItemType.pancakes);
          e.cookStep(ItemType.batter);
        },
      ),
      'pool': (
        '/hotel/facility/pool',
        () {
          e.startMission(firstWith(ObjectiveType.chore).missionId);
          e.startChore(FacilityId.pool, 'pool_towels');
        },
      ),
      'spa': (
        '/hotel/facility/spa',
        () => e.startChore(FacilityId.spa, 'spa_room'),
      ),
      'playroom': ('/hotel/facility/playroom', () {}),
      'garden': ('/hotel/facility/garden', () {}),
      'laundry': (
        '/hotel/laundry',
        () => e.startMission(firstWith(ObjectiveType.laundryFold).missionId),
      ),
      'maintenance': (
        '/hotel/maintenance',
        () => e.startMission(firstWith(ObjectiveType.fix).missionId),
      ),
      'staff': ('/hotel/staff', () {}),
      'upgrades': ('/hotel/upgrades', () {}),
      'properties': ('/hotel/properties', () {}),
      'makeover': (
        '/makeover',
        () => e.placeDecor('lobby', 'plant_small', .3, .8),
      ),
      'roleplay': ('/roleplay', () {}),
      'settings': ('/settings', () {}),
    };

    Directory('build/screens').createSync(recursive: true);
    final problems = <String>[];
    final origOnError = FlutterError.onError;
    var current = '';
    FlutterError.onError = (d) {
      final text = d.toString();
      final ours = RegExp(
        r'package:hotel_management_game/[^\n]+',
      ).allMatches(text).map((m) => m.group(0)).take(4).join(' | ');
      problems.add(
        '$current: ${d.exceptionAsString().split('\n').first} @ $ours',
      );
      if (text.contains('overflowed')) {
        problems.add(
          text
              .split('\n')
              .where(
                (l) =>
                    l.contains('creator') ||
                    l.contains('file:///') ||
                    l.contains('Row'),
              )
              .take(6)
              .join('\n'),
        );
      }
    };
    for (final entry in scenarios.entries.where(
      (e) => only == null || only.split(',').contains(e.key),
    )) {
      entry.value.$2();
      var route = entry.value.$1;
      if (entry.key == 'room_dirty') {
        final dirty = e.hotel.rooms
            .where(
              (r) =>
                  r.cleaning != null && r.roomState == RoomState.needsCleaning,
            )
            .firstOrNull;
        route = '/hotel/room/${dirty?.roomId ?? e.hotel.rooms.first.roomId}';
      }
      for (final s in sizes.entries) {
        current = '${entry.key}/${s.key}';
        tester.view.physicalSize = s.value * 2;
        tester.view.devicePixelRatio = 2;
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: ProviderScope(
              key: UniqueKey(),
              overrides: [initialGameProvider.overrideWithValue(e.state)],
              child: HappyHotelApp(initialLocation: route),
            ),
          ),
        );
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        // Every control a child can touch must actually receive the touch.
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        for (final el
            in find
                .byWidgetPredicate((w) => w is DraggableThing || w is Bouncy)
                .evaluate()) {
          final box = el.renderObject;
          if (box is! RenderBox || !box.hasSize || box.size.isEmpty) continue;
          final center = box.localToGlobal(box.size.center(Offset.zero));
          if (center.dx < 0 ||
              center.dy < 0 ||
              center.dx > screen.width ||
              center.dy > screen.height) {
            continue;
          }
          // Scrolled out of its own list is fine: the child can scroll to it.
          final scroll = el.findAncestorStateOfType<ScrollableState>();
          if (scroll != null) {
            // ignore: use_build_context_synchronously
            final vb = scroll.context.findRenderObject()! as RenderBox;
            final rect = vb.localToGlobal(Offset.zero) & vb.size;
            if (!rect.deflate(2).contains(center)) continue;
          }
          final r = HitTestResult();
          WidgetsBinding.instance.hitTestInView(r, center, tester.view.viewId);
          final ok = r.path.any(
            (e) =>
                e.target is RenderObject &&
                _isDescendant(e.target as RenderObject, box),
          );
          if (!ok) {
            final w = el.widget;
            final label = w is Bouncy ? (w.semantics ?? '') : '';
            // Name the first widget along the hit path that carries a key or is one of ours.
            String top = 'nothing';
            for (final e in r.path) {
              final t = e.target;
              if (t is RenderObject && t.debugCreator is DebugCreator) {
                final w = (t.debugCreator! as DebugCreator).element.widget;
                if (w.key != null ||
                    w.runtimeType.toString().startsWith('_') == false &&
                        w.runtimeType.toString().contains(
                          RegExp(
                            'Card|Chip|Tray|Panel|Bubble|Board|Rail|Bar|List|Guide',
                          ),
                        )) {
                  top = '${w.runtimeType}${w.key ?? ''}';
                  break;
                }
              }
            }
            problems.add(
              '${entry.key}/${s.key}: covered ${w.key ?? w.runtimeType} $label  by $top',
            );
          }
        }
        final ex = tester.takeException();
        if (ex != null) problems.add('${entry.key}/${s.key}: $ex');
        final ro =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final img = await ro.toImage(pixelRatio: 1);
          final png = await img.toByteData(format: ui.ImageByteFormat.png);
          File(
            'build/screens/${entry.key}_${s.key}.png',
          ).writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
    }
    await tester.pumpWidget(const SizedBox());
    FlutterError.onError = origOnError;
    tester.view.reset();
    // ignore: avoid_print
    print(problems.isEmpty ? 'NO LAYOUT PROBLEMS' : problems.join('\n'));
  });
}
