# Events App: Flutter + FastAPI

A small full-stack app. A **Flutter** client (web, Android, iOS) lists, shows and creates events from a **FastAPI** REST backend.

> 🔗 **Live demo:** https://ali-abdulqawi.github.io/flutter-fastapi-events-app/
> 📘 **API docs:** https://flutter-fastapi-events-app.onrender.com/docs

![App screenshot](docs/screenshot.png) <!-- add a screenshot or GIF here -->

## Features
- Event list with pull-to-refresh, plus loading, empty and error states (with a Retry button)
- Event detail screen
- Add-event form with validation and a date/time picker (`POST /events`)
- Arabic titles display right-to-left automatically
- Light and dark theme (Material 3)

## Tech stack
| Layer | Tools |
|-------|-------|
| Client | Flutter, Dart, `http`, `intl` |
| Backend | Python, FastAPI, Pydantic, Uvicorn |

## Architecture
```
Flutter app (Web / Android / iOS)
        │  HTTP + JSON
        ▼
FastAPI  ──  Pydantic validation  ──  in-memory store (seed data)
```

## API endpoints
| Method | Path | Description |
|--------|------|-------------|
| GET | `/events` | List events, sorted by date. Optional `?q=` filters by title or location |
| GET | `/events/{id}` | Get one event (404 if not found) |
| POST | `/events` | Create an event (422 on invalid input) |

Interactive docs are at `/docs` when the server is running.

## Project structure
```
backend/
  main.py                 # FastAPI app and endpoints
  requirements.txt
events_app/               # Flutter project
  lib/
    main.dart             # app entry and theme
    config.dart           # API base URL (switch local / deployed here)
    models/event.dart     # Event model and JSON parsing
    services/api_service.dart
    screens/              # list, detail and add-event screens
    widgets/event_card.dart
```

## Run locally

**Requirements:** [Flutter SDK](https://docs.flutter.dev/get-started/install), Python 3.9+, Chrome.

### 1. Start the backend
```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```
Check it at http://localhost:8000/events or http://localhost:8000/docs.

### 2. Start the Flutter app
In a second terminal:
```bash
cd events_app
flutter pub get
flutter run -d chrome
```

### Pointing the app at a different API
The base URL is set in `events_app/lib/config.dart` and can be overridden at run time without editing code:
```bash
# Android emulator (localhost there is the emulator itself, so use 10.0.2.2)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Deployed backend
flutter run -d chrome --dart-define=API_BASE_URL=https://YOUR-API.onrender.com
```
For Android, make sure `android/app/src/main/AndroidManifest.xml` includes the internet permission, and for plain `http://` during development add `android:usesCleartextTraffic="true"` to the `<application>` tag.

## Deploy (free)

**Backend on Render**
1. Create a new Web Service from this repo, with root directory `backend`.
2. Build command: `pip install -r requirements.txt`
3. Start command: `uvicorn main:app --host 0.0.0.0 --port $PORT`
4. In `main.py`, change `allow_origins` from `"*"` to your GitHub Pages URL.

**Frontend on GitHub Pages**
```bash
cd events_app
flutter build web --release \
  --dart-define=API_BASE_URL=https://YOUR-API.onrender.com \
  --base-href /flutter-fastapi-events-app/
```
Publish the contents of `events_app/build/web` to a `gh-pages` branch and enable Pages in the repo settings.

> Free Render instances sleep when idle, so the first request can take 30–50 seconds. The app shows a loading spinner until the data arrives.

## Troubleshooting
- **"Could not reach the server":** the backend isn't running, or `API_BASE_URL` points to the wrong address.
- **Blank list on the web build:** check the browser console for a CORS error and confirm `CORSMiddleware` allows your site's origin.
- **Added events disappear after a restart:** data is stored in memory, so it resets whenever the server restarts.

## Ideas for next steps
- Replace the in-memory store with SQLite or PostgreSQL
- Add a search bar using `GET /events?q=`
- Add edit and delete
- Use the app as a front end for an AI agent, for example a chat screen
