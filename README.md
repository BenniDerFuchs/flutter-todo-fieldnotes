# To Do Liste (Flutter) — To-Do List

A lightweight Flutter app to create, search and manage notes / todos with a clean feature-based structure.

## ✨ Features
- Create items (title + content) with form validation
- List view with live search
- Detail screen
- Swipe-to-delete with Undo (SnackBar)
- Persistent storage via SharedPreferences (notes survive refresh/restart)
- Light/Dark mode toggle (with persistence)

## 🧱 Tech Stack
- Flutter (Web: Chrome)
- Feature-based structure: `domain / data / presentation`
- Local persistence: SharedPreferences + JSON serialization
- Navigator routing (MaterialPageRoute)

## 📸 Screenshots
<p float="left">
  <img src="screenshots/home.png" width="280" />
  <img src="screenshots/home_2.png" width="280" />
  <img src="screenshots/add.png" width="280" />
</p>

## ▶️ Run locally
```bash
flutter pub get
flutter run -d chrome
