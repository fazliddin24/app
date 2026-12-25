# LoveStory (Flutter)

Uzbek couple app written in Flutter and Dart: days together, shared memories, a watch-together film room, and profile settings.

The Next.js web app stays in the repository root. This Flutter client lives in `mobile/`.

## Run

```bash
cd mobile
flutter pub get
flutter run
```

Linux desktop and Chrome are supported for local runs. Android and iOS projects are included for device builds.

## Local-only data

This first Flutter version stores everything on the device:

- accounts and passwords
- couple profile, invite code, and day count
- memories, comments, photos, and videos
- film rooms, chat, and chosen videos
- profile fields and light/dark theme

There is no shared backend yet. A partner can join with an invite code only on the **same device**, by logging into a second local account. Film Room create/join, video, and chat also work only on that device. Cross-phone sync needs a server later.

## Checks

```bash
cd mobile
flutter analyze
flutter test
```
