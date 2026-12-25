# LoveStory

Private couple app: days together, shared memories, a watch-together film room, and profile settings. UI is in Uzbek.

## Run locally

```bash
npm install
npm run dev
```

Open [http://localhost:3000](http://localhost:3000). Local data is stored in `.pglite/`. When `DATABASE_URL` is set, the app uses Postgres.

## Features

- Register / login, couple create or join with an invite code
- Home day-count, share sheet, couple photo
- Memories with comments
- Film Room with shared video and chat (same server, polling)
- Profile edits, light/dark theme, version check
