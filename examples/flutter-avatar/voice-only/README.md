# Flutter Avatar (voice-only)

A Flutter (iOS and Android) demo app that talks to a Kaltura Agent **by voice only**: no avatar video on screen. The page in a tiny WebView, hidden behind a native assistant bar, mounts the SDK with `avatar.voiceOnly()`, so the SDK keeps the avatar video in a hidden element of its own and only the agent's voice plays. The bar sits above the tab bar and shows what the agent is doing (connecting, listening, speaking, paused, muted), with a speaking indicator and a mute button (no action yet) drawn in Flutter. The agent also calls native client tools, such as navigating between tabs and proposing a workout plan.

This is the Flutter counterpart of [react-native-avatar/voice-only](../../react-native-avatar/voice-only): the same fitness-coach screens, the same page and JSON bridge, the same four client tools, and the same agent (see [native-avatar-agent](../../native-avatar-agent)).

## What it shows

- A voice-only session: the page mounts the SDK with `avatar.voiceOnly()`, which renders nothing, and only plays the agent's voice. All the UI is native.
- A promo that offers the voice coach a moment after launch. Accepting it shows the assistant bar, which connects right away.
- Tapping the bar pauses and resumes the conversation. The speaker button shows the mute state but has no action yet. When the agent ends the call, tapping the bar connects again on the same thread.
- The **⋮** menu in the top right corner: **Show avatar** brings the bar back after the promo was dismissed, and **New avatar session** forgets the conversation and starts a new one.
- Client tools: `get_training_summary`, `go_to`, `propose_workout_plan` and `get_plan_result`.
- Resuming the conversation: the app keeps the thread ID in memory, so a session started after the app comes back from the background continues the same conversation. Killing the app forgets it.

## Prerequisites

- Flutter 3.50 or later (Dart 3.14 or later). Check with `flutter --version`, and run `flutter doctor` to see what else is missing
- iOS: Xcode 16 or later with an iOS Simulator, on iOS 15 or later
- Android: Android Studio with an Android emulator or a connected device (USB debugging enabled), and the Android SDK set up for Flutter (`flutter doctor --android-licenses`)
- A device or simulator with a microphone, for the voice conversation

See the Flutter [Get started](https://docs.flutter.dev/get-started) guide if any of these are missing.

## Configuration

Create a `.env` file from the template and fill in your Kaltura Agent IDs:

```sh
cp .env.example .env
```

```sh
PARTNER_ID=<your partner id>
WIDGET_ID=<your widget id>
```

| Variable | What it is |
| --- | --- |
| `PARTNER_ID` | Your Kaltura partner ID (a number) |
| `WIDGET_ID` | The widget ID of the agent you created with [native-avatar-agent](../../native-avatar-agent) |

Flutter reads the file at build time with `--dart-define-from-file=.env`, and the app reads the values with `String.fromEnvironment`. They are baked into the build, so rebuild (not hot reload) after changing `.env`. Without them, the assistant bar says "Set PARTNER_ID and WIDGET_ID in .env" instead of connecting.

## Run it

Install the dependencies:

```sh
flutter pub get
```

Start a simulator or emulator (or connect a device), then:

```sh
flutter run --dart-define-from-file=.env
```

With more than one device available, pick one with `-d`, for example `flutter run -d iPhone --dart-define-from-file=.env`. List them with `flutter devices`.

From an IDE, add `--dart-define-from-file=.env` to the run configuration: **Additional run args** in Android Studio, or `"args": ["--dart-define-from-file=.env"]` in a VS Code `launch.json`.

The first time the assistant connects, allow the microphone.

### Release build

```sh
flutter run --release --dart-define-from-file=.env
```

To only build: `flutter build apk --dart-define-from-file=.env` (written to `build/app/outputs/flutter-apk/app-release.apk`) or `flutter build ios --dart-define-from-file=.env`. In this example the Android release build is signed with the debug keystore, which is fine for testing but not for Google Play. For a store build, set up your own signing (see [Build and release an Android app](https://docs.flutter.dev/deployment/android) and [Build and release an iOS app](https://docs.flutter.dev/deployment/ios)). Never commit a keystore or its passwords.

The app ID is `com.kaltura.flutter_avatar` on Android and `com.kaltura.flutterAvatar` on iOS.

## How it works

The avatar code is in [`lib/avatar`](lib/avatar):

- [`avatar_html.dart`](lib/avatar/avatar_html.dart) renders the page for each session, with your IDs, the dynamic variables, the member's pause and the saved conversation thread written into it as JSON values. The page loads the avatar SDK and mounts it with `avatar.voiceOnly()`. It passes no element: the SDK adds a hidden element for the avatar video to the page (the connection needs the video in the DOM) and removes it when the session is removed.
- [`avatar_session.dart`](lib/avatar/avatar_session.dart) loads the page into a `WebViewController` with an `https` base URL, so the page is a secure context that may use the microphone. It turns off the user-gesture requirement for media, grants the page's microphone request (on Android only after the app holds `RECORD_AUDIO`), and handles the page's messages. The page posts them with `window.FlutterBridge.postMessage(...)`, a JavaScript channel, and the app answers by running `window.onToolResult`, `window.onScreenChanged`, `window.onAgentText` or `window.onPausedChange` in the page.
- [`voice_assistant.dart`](lib/avatar/voice_assistant.dart) draws the assistant bar, with the 16 × 16 WebView behind the card. The session connects as soon as the bar is shown.
- [`tool_runner.dart`](lib/avatar/tool_runner.dart) and [`native_tools.dart`](lib/avatar/native_tools.dart) run the agent's client tools. `propose_workout_plan` answers as soon as the plan sheet opens, so the agent keeps talking. When the member saves or dismisses the sheet, the app sends the agent the text `[app event] plan_decided`, and the agent calls `get_plan_result` to read the decision.
- [`dynamic_variables.dart`](lib/avatar/dynamic_variables.dart) sends the member's name, goal, current screen and Progress period to the agent, and `avatar_session.dart` sends them again whenever they change.
- The conversation thread ID is kept in memory ([`thread.dart`](lib/avatar/thread.dart)) while the app runs, so every page the app mounts resumes the conversation. A cold start begins a new one, and **New avatar session** clears it.

### Pause and reconnect

The app keeps two kinds of state apart: what the member chose (paused) and what the page reports from the SDK (connection status, paused, speaking). The bar's status comes from what the page reports. The member's pause is passed to every new page, which pauses the session as soon as it connects. When the SDK reports `disconnecting`, the bar says the call ended, and a tap mounts a new page, running, that connects again on the saved thread.

### Lifecycle

The app drives the session, not the page. When the app goes to the background (`AppLifecycleState.paused`), it unloads the page and removes the WebView, which ends the session, and an open plan sheet closes without waking the agent. When the app comes back (`resumed`), it mounts a new page with the saved thread and the member's pause, so the conversation continues, paused if the member had paused it. An inactive app (the app switcher or Control Center on iOS) keeps the session.

### Dependencies

| Package | Why |
| --- | --- |
| `webview_flutter`, `webview_flutter_android`, `webview_flutter_wkwebview` | The WebView that runs the session, and the platform settings for media playback, inline playback and the microphone request |
| `permission_handler` | Asks for the microphone on Android before the WebView may use it (iOS prompts on its own) |

The full guide, with the bridge contract, client tools, permissions and lifecycle, is [Avatar in Native Apps](https://docs.kaltura.com/docs/conversational-agents/conversational-agents/integrations/native-apps).

## Other commands

```sh
flutter analyze   # static analysis
```

## Troubleshooting

- **The bar stays on "Connecting":** check that `PARTNER_ID` and `WIDGET_ID` in `.env` are correct, and that you ran with `--dart-define-from-file=.env`. Then stop the app and run it again, because hot reload does not pick up new values.
- **The agent cannot hear you on Android:** allow the microphone in the app's settings, then start a new session from the **⋮** menu. On an emulator, turn on the host microphone in the emulator's extended controls.
- **The agent cannot hear you on iOS:** allow the microphone in **Settings > Flutter Avatar**.
- **iOS build fails after changing dependencies:** run `flutter clean`, then `flutter pub get`, then build again.
- **Android build fails with a stale cache:** run `flutter clean`, then build again.
