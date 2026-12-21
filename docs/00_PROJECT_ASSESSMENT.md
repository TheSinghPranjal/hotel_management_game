# Project Assessment (Stage 0)

Date: 2026-12-18

| Item | Finding |
|---|---|
| Flutter | 3.41.6 (framework db50e20168) |
| Dart | 3.11.4 (`sdk: ^3.11.3`) |
| Project state | Untouched `flutter create` template (counter app in `lib/main.dart`, one widget test) |
| Dependencies (before) | `cupertino_icons`, `flutter_lints` |
| Architecture | None yet – no state management, no navigation, no assets |
| Storage | None |
| Android | Kotlin DSL Gradle, namespace `com.the_lazy_bear_club.hotel_management_game`, Java 17, debug signing for release |
| iOS | Swift `AppDelegate` + `SceneDelegate`, portrait + landscape allowed in Info.plist |
| Other platforms | macOS, Linux, Windows, Web folders present (kept untouched) |
| Toolchains on this machine | Xcode 27.3, Android SDK + NDK, OpenJDK 17, Python 3 + Pillow 11.3 |

## What is preserved
The application id, Gradle setup, Xcode project, platform folders and lint configuration are kept. The counter demo in `lib/main.dart` and `test/widget_test.dart` is replaced, because nothing in it is reused.

## Dependencies added
| Package | Why |
|---|---|
| `flutter_riverpod` 2.6 | Granular state (`Notifier`, `select`) |
| `go_router` 17 | Declarative navigation between hotel areas |
| `hive_ce` / `hive_ce_flutter` | Offline persistence (maintained Hive fork, no code generation needed: we store JSON) |
| `audioplayers` | Sound effects and music loop |
| `flutter_tts` | Optional spoken narration ("Voice" toggle) using the device's own speech engine, so no voice recordings are shipped |
| `path_provider` | Hive storage folder |

No Flame: all movement is simple tweening, so `AnimationController` is enough.

## Platform configuration changes
* Android `AndroidManifest.xml`: `screenOrientation="sensorLandscape"`.
* iOS `Info.plist`: landscape-left/right only (iPhone and iPad), `UIRequiresFullScreen`.
* Runtime: `SystemChrome.setPreferredOrientations` landscape and immersive sticky mode.
