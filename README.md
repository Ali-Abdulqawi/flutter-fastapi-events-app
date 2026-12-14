# Events App — Flutter + FastAPI

A small full-stack app: a **Flutter** client (mobile + web) that lists, shows and creates events from a **FastAPI** REST backend.

> 🔗 Live demo: _add your GitHub Pages link here_  ·  API docs: _add your deployed `/docs` link here_

![screenshot](docs/screenshot.png) <!-- add a screenshot or GIF -->

## Features
- Event list with pull-to-refresh, loading, empty and error states (with Retry)
- Event detail screen
- Add-event form with validation and date/time picker (`POST /events`)
- Arabic text shown right-to-left automatically
- Light/dark theme (Material 3)

## Architecture
```
Flutter app (Android / iOS / Web)
        │  HTTP + JSON
        ▼
FastAPI  ──  Pydantic validation  ──  in-memory store (seed data)
```

## Project structure
```
backend/
  main.py              # FastAPI app: GET /events, GET /events/{id}, POST /events
  requirements.txt
flutter_app/lib/
  main.dart            # app entry + theme
  config.dart          # API base URL (switch local / deployed here)
  models/event.dart    # Event model + JSON parsing
  services/api_service.dart
  screens/             # list, detail, add
  widgets/event_card.dart
```

## Run locally

### 1. Backend
```bash
cd backend
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```
Open http://localhost:8000/docs to try the endpoints.

### 2. Flutter app
First time only — create the Flutter project and drop in the code:
```bash
flutter create events_app
cd events_app
flutter pub add http intl
# replace the generated lib/ folder with flutter_app/lib/ from this repo
```
Run it:
```bash
flutter run -d chrome                                        # web
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000  # Android emulator
```
> On the Android emulator `localhost` is the emulator itself — use `10.0.2.2`.
> For Android, also make sure `android/app/src/main/AndroidManifest.xml` has
> `<uses-permission android:name="android.permission.INTERNET"/>`, and for plain
> `http://` add `android:usesCleartextTraffic="true"` to the `<application>` tag (dev only).

## Deploy (free)

**Backend → Render**
1. New → Web Service → connect this repo, root directory `backend`
2. Build: `pip install -r requirements.txt`
3. Start: `uvicorn main:app --host 0.0.0.0 --port $PORT`
4. In `main.py`, set `allow_origins` to your GitHub Pages URL.

**Frontend → GitHub Pages**
```bash
flutter build web --release \
  --dart-define=API_BASE_URL=https://YOUR-API.onrender.com \
  --base-href /events-app/
```
Push the contents of `build/web` to a `gh-pages` branch (or the `docs/` folder) and enable Pages in repo settings.

> Free Render instances sleep when idle — the first request can take ~30–50 s. The app shows a loading spinner, then the data.

## Next ideas
- Swap the in-memory store for SQLite/PostgreSQL
- Search bar using `GET /events?q=`
- Turn the list into a chat front end for an AI agent
