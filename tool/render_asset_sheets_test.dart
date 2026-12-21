// Renders the procedural artwork into PNG reference sheets.
// Run: flutter test tool/render_asset_sheets_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_management_game/core/art/character_painter.dart';
import 'package:hotel_management_game/core/art/furniture_painter.dart';
import 'package:hotel_management_game/core/art/item_painter.dart';
import 'package:hotel_management_game/core/art/palette.dart';
import 'package:hotel_management_game/core/art/scenes.dart';
import 'package:hotel_management_game/core/art/scenes_more.dart';
import 'package:hotel_management_game/core/engine/enums.dart';
import 'package:hotel_management_game/features/decoration/data/decor_catalog.dart';
import 'package:hotel_management_game/features/progression/data/properties.dart';
import 'package:hotel_management_game/features/guests/data/characters.dart';

Future<void> renderPng(
  String path,
  Size size,
  void Function(Canvas, Size) draw,
) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  draw(c, size);
  final img = await rec.endRecording().toImage(
    size.width.toInt(),
    size.height.toInt(),
  );
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  final f = File(path)..createSync(recursive: true);
  f.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('render character sheets', (tester) async {
    await tester.runAsync(() async {
      const cell = Size(160, 200);
      final ids = characters.keys.toList();
      // Roster sheet: every character idle.
      await renderPng(
        'assets/generated/characters/roster.png',
        Size(cell.width * 8, cell.height * ((ids.length + 7) ~/ 8)),
        (c, s) {
          c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFFFF3E2));
          for (var i = 0; i < ids.length; i++) {
            c.save();
            c.translate((i % 8) * cell.width, (i ~/ 8) * cell.height);
            CharacterPainter(
              characters[ids[i]]!,
              pose: Pose.idle,
            ).paint(c, cell);
            c.restore();
          }
        },
      );
      // Pose sheets per main guest: 13 poses x 8 frames.
      for (final id in ids) {
        await renderPng(
          'assets/generated/characters/${id}_sheet.png',
          Size(cell.width * 8, cell.height * Pose.values.length),
          (c, s) {
            for (final p in Pose.values) {
              for (var f = 0; f < 8; f++) {
                c.save();
                c.translate(f * cell.width, p.index * cell.height);
                CharacterPainter(
                  characters[id]!,
                  pose: p,
                  phase: f / 8,
                ).paint(c, cell);
                c.restore();
              }
            }
          },
        );
      }
    });
  });

  testWidgets('render items, decor and scenes', (tester) async {
    await tester.runAsync(() async {
      const cell = Size(120, 120);
      final items = ItemType.values;
      await renderPng(
        'assets/generated/items/items.png',
        Size(cell.width * 10, cell.height * ((items.length + 9) ~/ 10)),
        (c, s) {
          c.drawRect(Offset.zero & s, Paint()..color = Palette.paper);
          for (var i = 0; i < items.length; i++) {
            c.save();
            c.translate((i % 10) * cell.width, (i ~/ 10) * cell.height);
            ItemPainter(items[i]).paint(c, cell);
            c.restore();
          }
        },
      );
      final kinds = DecorKind.values;
      await renderPng(
        'assets/generated/decor/decor.png',
        Size(cell.width * 7, cell.height * ((kinds.length + 6) ~/ 7)),
        (c, s) {
          c.drawRect(Offset.zero & s, Paint()..color = Palette.paper);
          for (var i = 0; i < kinds.length; i++) {
            c.save();
            c.translate((i % 7) * cell.width, (i ~/ 7) * cell.height);
            DecorPainter(kinds[i], Palette.accent).paint(c, cell);
            c.restore();
          }
        },
      );
      const sz = Size(800, 450);
      final t = ValueNotifier(.3);
      final scenes = <String, List<CustomPainter>>{
        'lobby': [const LobbyPainter(), const LobbyPainter(level: 3)],
        'room': [
          const RoomInteriorPainter(
            type: RoomType.standard,
            made: false,
            pillows: 0,
            towelsHung: false,
            soap: false,
            paper: false,
            bathroomClean: false,
          ),
          const RoomInteriorPainter(
            type: RoomType.vipSuite,
            roomLevel: 3,
            bedLevel: 2,
            furnitureLevel: 3,
          ),
          const RoomInteriorPainter(type: RoomType.twin),
          const RoomInteriorPainter(
            type: RoomType.kidsTheme,
            lightsOn: false,
            curtainsOpen: false,
          ),
        ],
        'corridor': [const CorridorPainter(floor: 1)],
        'restaurant': [
          const RestaurantPainter(),
          const RestaurantPainter(level: 3, kitchenLevel: 3),
        ],
        'pool': [const PoolPainter(), WaterPainter(t)],
        'spa': [const SpaPainter(level: 3)],
        'playroom': [const PlayroomPainter(level: 3)],
        'laundry': [const LaundryPainter()],
        'workshop': [const WorkshopPainter()],
        'garden': [const GardenPainter(level: 3)],
        'rooftop': [const RooftopPainter()],
        for (final p in properties)
          'exterior_${p.id}': [ExteriorPainter(property: p, level: 2)],
        'exterior_night': [
          ExteriorPainter(property: properties.first, level: 3, night: true),
        ],
        'map': [
          HotelMapPainter(
            property: properties.first,
            unlocked: {
              'lobby',
              'floor1',
              'restaurant',
              'laundry',
              'garden',
              'pool',
            },
          ),
        ],
      };
      for (final e in scenes.entries) {
        // pool: draw the water layer over the scene; others: one image per painter
        if (e.key == 'pool') {
          await renderPng('assets/generated/scenes/pool.png', sz, (c, s) {
            for (final p in e.value) {
              p.paint(c, s);
            }
          });
          continue;
        }
        for (var i = 0; i < e.value.length; i++) {
          await renderPng(
            'assets/generated/scenes/${e.key}${e.value.length > 1 ? '_$i' : ''}.png',
            sz,
            (c, s) => e.value[i].paint(c, s),
          );
        }
      }
      await renderPng(
        'assets/generated/scenes/machines.png',
        const Size(400, 240),
        (c, s) {
          c.drawRect(Offset.zero & s, Paint()..color = Palette.paper);
          MachinePainter(
            dryer: false,
            running: true,
            t: t,
            load: const [Palette.sky, Palette.cream],
          ).paint(c, const Size(200, 240));
          c.translate(200, 0);
          MachinePainter(
            dryer: true,
            running: false,
            t: t,
          ).paint(c, const Size(200, 240));
        },
      );
      await renderPng(
        'assets/generated/scenes/doors.png',
        const Size(300, 200),
        (c, s) {
          c.drawRect(Offset.zero & s, Paint()..color = Palette.wall);
          const DoorPainter(
            number: 101,
            color: Palette.sky,
          ).paint(c, const Size(100, 200));
          c.translate(150, 0);
          const DoorPainter(
            number: 102,
            color: Palette.accent,
            open: .7,
            badge: Palette.garden,
          ).paint(c, const Size(100, 200));
        },
      );
    });
  });
}
