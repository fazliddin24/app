# LoveStory

Private couple app: days together, shared memories, a watch-together film room, and profile settings. UI is in Uzbek.

The repository contains two clients:

- Web app at the repository root (Next.js)
- Flutter app in [`mobile/`](mobile/)

## Web app

```bash
npm install
npm run dev
```

Open [http://localhost:3000](http://localhost:3000). Local data is stored in `.pglite/`. When `DATABASE_URL` is set, the app uses Postgres.

## Flutter app

```bash
cd mobile
flutter pub get
flutter run
```

The first Flutter version stores accounts, couple data, memories, film rooms, profile, and theme **on the device**. There is no shared backend yet, so a partner can join only on the same device with a second local account.

## Features

- Register / login, couple create or join with an invite code
- Home day-count, share sheet, couple photo
- Memories with comments
- Film Room with shared video and chat
- Profile edits, light/dark theme, version check
