# ⚽ FreeStream Football App

Free football live streaming Android app — Flutter + Riverpod

---

## 📁 Project Structure

```
lib/
├── main.dart                    # Entry point
├── app.dart                     # MaterialApp + GoRouter setup
│
├── core/
│   ├── theme/app_theme.dart     # Dark theme, colors, text styles
│   └── constants/app_constants.dart  # API URLs, league IDs
│
├── models/
│   ├── match_model.dart         # Match data class + fromJson
│   ├── stream_link_model.dart   # StreamLinkModel (m3u8 / embed)
│   └── models.dart              # HighlightModel + StandingModel
│
├── services/
│   └── sports_api_service.dart  # TheSportsDB API + stream fetcher
│
├── providers/
│   └── app_providers.dart       # All Riverpod providers
│
├── features/
│   ├── shell/main_shell.dart    # Bottom navigation shell
│   ├── home/home_screen.dart    # Live + upcoming matches
│   ├── schedule/               # (in screens.dart) Date + league filter
│   ├── stream/stream_screen.dart # Video player (WebView + HLS)
│   ├── highlights/             # YouTube highlights
│   └── table/                  # League standings
│
└── widgets/
    └── shared_widgets.dart      # MatchCard, TeamLogo, LiveBadge, Shimmer
```

---

## 🚀 Setup

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Android permissions
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>

<!-- Inside <application> tag: -->
<application
    android:usesCleartextTraffic="true"   <!-- for http streams -->
    ...>
```

### 3. WebView setup (android/app/build.gradle)
```groovy
android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 21   // minimum for webview_flutter
    }
}
```

---

## 🔴 Adding Real Stream Links

Edit `lib/services/sports_api_service.dart` → `fetchStreamLinks()`:

```dart
// Option A: Your own backend
final uri = Uri.parse('https://your-backend.com/api/streams/$matchId');
final response = await _client.get(uri);
final data = json.decode(response.body);
return (data['streams'] as List)
    .map((s) => StreamLinkModel.fromJson(s))
    .toList();
```

Your backend response format:
```json
{
  "streams": [
    {
      "name": "Stream 1 (HD)",
      "url": "https://example.com/stream.m3u8",
      "type": "m3u8",
      "quality": "HD",
      "referer": "https://referer-site.com"
    },
    {
      "name": "Stream 2 (Embed)",
      "url": "https://embedsite.com/watch/12345",
      "type": "embed",
      "quality": "HD"
    }
  ]
}
```

---

## 📦 Key Packages

| Package | Use |
|---|---|
| `flutter_riverpod` | State management |
| `go_router` | Navigation |
| `webview_flutter` | Embed/iframe streams |
| `better_player` | HLS/M3U8 streams |
| `http` | API calls |
| `cached_network_image` | Team logos |
| `shimmer` | Loading skeleton |

---

## 🔑 Free APIs Used

- **TheSportsDB** — Match schedule, standings, team logos
    - Base: `https://www.thesportsdb.com/api/v1/json/3/`
    - Free tier: schedule, standings, team info

---

## 📱 Build APK

```bash
# Debug APK
flutter build apk --debug

# Release APK (needs keystore)
flutter build apk --release

# Split APKs (smaller size)
flutter build apk --split-per-abi
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

---

## 💡 Tips

1. **Stream links dead?** Auto-fallback logic add করুন `stream_screen.dart` এ
2. **Notifications?** `firebase_messaging` add করুন live match alerts এর জন্য
3. **Backend?** Node.js / Python দিয়ে stream link aggregator বানান
4. **Ad revenue?** `google_mobile_ads` package add করুন