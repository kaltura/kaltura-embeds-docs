# Kaltura Embeds Docs: Examples

Runnable examples for building with Kaltura embeds: conversational avatars, chat and Dynamic UI, in web pages and native apps.

Each example is self-contained: its own folder, its own README with the exact setup and run commands. Bring your own Kaltura IDs through a local `.env` file; nothing account-specific is committed.

Documentation: [docs.kaltura.com](https://docs.kaltura.com/docs/conversational-agents/conversational-agents)

## Examples

| Example | What it shows | Docs |
| --- | --- | --- |
| [react-native-avatar/headless](examples/react-native-avatar/headless) | A React Native (iOS and Android) fitness-coach app with the avatar hosted in a WebView in headless mode: the SDK renders only the avatar video, shown in a draggable, dockable window over the app's own screens, with mute and end buttons that the app draws in the page. A JSON bridge between the page and native code, client tools that switch tabs and open a workout-plan sheet, and resuming a conversation. | [Avatar in Native Apps](https://docs.kaltura.com/docs/conversational-agents/conversational-agents/integrations/native-apps) |
| [react-native-avatar/contained](examples/react-native-avatar/contained) | The same app in contained mode: the SDK renders the whole stage, controls included, and the app opens it full screen inside the safe area and closes it when the session disconnects. Same bridge, client tools and conversation resume as the headless variant. | [Avatar in Native Apps](https://docs.kaltura.com/docs/conversational-agents/conversational-agents/integrations/native-apps) |
| [react-native-avatar/voice-only](examples/react-native-avatar/voice-only) | The fitness-coach app, voice only: no avatar video. The page in a tiny WebView hidden behind a native assistant bar above the tabs mounts the SDK with `avatar.voiceOnly()`, which keeps the video in a hidden element of its own. The bar shows connecting, listening, speaking, paused and muted states, pauses and resumes on tap, and reconnects after the agent ends the call. Same bridge, four client tools and conversation resume as the headless variant. | [Avatar in Native Apps](https://docs.kaltura.com/docs/conversational-agents/conversational-agents/integrations/native-apps) |
| [flutter-avatar/voice-only](examples/flutter-avatar/voice-only) | The fitness-coach app in Flutter (iOS and Android), voice only: no avatar video, the page in a tiny WebView hidden behind a native assistant bar above the tabs mounts the SDK with `avatar.voiceOnly()`. The bar shows connecting, listening, speaking, paused and muted states, pauses and resumes on tap, and reconnects after the agent ends the call. Same bridge, four client tools and conversation resume as the React Native app. | [Avatar in Native Apps](https://docs.kaltura.com/docs/conversational-agents/conversational-agents/integrations/native-apps) |
| [native-android-avatar/headless](examples/native-android-avatar/headless) | The same fitness-coach app as a native Android app (Kotlin and Jetpack Compose), with the avatar in a WebView in headless mode: a draggable, dockable window with mute and end buttons drawn in the page, the same page and JSON bridge, the same four client tools, and conversation resume. | [Avatar in Native Apps](https://docs.kaltura.com/docs/conversational-agents/conversational-agents/integrations/native-apps) |
| [native-android-avatar/contained](examples/native-android-avatar/contained) | The same native Android app in contained mode: the SDK renders the whole stage, controls included, and the app opens it full screen inside the safe area and closes it when the session disconnects. Same bridge, client tools and conversation resume as the headless variant. | [Avatar in Native Apps](https://docs.kaltura.com/docs/conversational-agents/conversational-agents/integrations/native-apps) |
| [native-ios-avatar/headless](examples/native-ios-avatar/headless) | The same fitness-coach app as a native iOS app (Swift and SwiftUI), with the avatar in a WKWebView in headless mode: a draggable, dockable window with mute and end buttons drawn in the page, the same page and JSON bridge, the same four client tools, and conversation resume. | [Avatar in Native Apps](https://docs.kaltura.com/docs/conversational-agents/conversational-agents/integrations/native-apps) |
| [native-ios-avatar/contained](examples/native-ios-avatar/contained) | The same native iOS app in contained mode: the SDK renders the whole stage, controls included, and the app opens it full screen inside the safe area and closes it when the session disconnects. Same bridge, client tools and conversation resume as the headless variant. | [Avatar in Native Apps](https://docs.kaltura.com/docs/conversational-agents/conversational-agents/integrations/native-apps) |
| [native-avatar-agent](examples/native-avatar-agent) | The agent behind the avatar examples: four client tools, prompts, persona and the scenario flow, plus instructions for an AI assistant to create the agent on your partner. Set this up first, then put the new agent's ID in the app's `.env`. | [Avatar in Native Apps](https://docs.kaltura.com/docs/conversational-agents/conversational-agents/integrations/native-apps) |

## Security

These are examples, written to be read and run, not hardened apps. Before you ship an app built from one, apply your platform's WebView security best practices yourself:

- **Navigation:** keep the WebView on the avatar page. Open any other link outside it, so no other site gets the bridge or the microphone.
- **Microphone and camera:** grant them only to the avatar page's origin.
- **Bridge:** accept messages only from the avatar page, and check every message before you act on it.
- **Content Security Policy:** limit the hosts the page may load from and connect to.
- **Logs:** every example logs bridge messages, tool arguments and the page's console in all builds, release builds included, so you can debug a release build. These logs carry the user's context. Decide what your app logs in production, and remove or redact the rest before you ship.
- **Secrets:** never put a KS, an admin secret or any other credential in the app or the page. The app gets only the widget ID and partner ID.
- **Dependencies:** keep the WebView packages and the rest of the app's dependencies up to date.

## Running an example

1. Create the agent the example talks to (for the avatar examples, follow [native-avatar-agent](examples/native-avatar-agent)). The React Native, Flutter, native Android and native iOS apps all use the same agent.
2. Copy the example's `.env.example` to `.env` and fill in your IDs.
3. Follow the example's own README: prerequisites and run commands differ per example (for instance, the React Native app needs Node 22.11 or later, Yarn 4 and an iOS or Android toolchain, the Flutter app needs Flutter 3.50 or later, the native Android app needs Android Studio, and the native iOS app needs Xcode 16 or later).

```bash
cd examples/<name>/<variant>
cp .env.example .env    # fill in your IDs
```

## Adding an example

1. Create `examples/<kebab-case-name>/`. If the example comes in variants, such as headless and contained, give each variant its own subfolder.
2. Keep it runnable on its own, and document every prerequisite and command in its README. Add no dependencies unless the example is about them.
3. Read every account-specific value (widget ID, partner ID, hosts) from `.env`, and commit a `.env.example` that lists them with comments. Never commit `.env`, a KS, or a secret.
4. Use fictional brands, people and data in scenarios.
5. Write a `README.md` with these sections: what it shows, run it, configuration, how it works, and a link to the matching docs page.
6. Add a row to the table above.

## Layout

```
kaltura-embeds-docs/
├── README.md
└── examples/
    ├── flutter-avatar/
    │   └── voice-only/          Flutter app, voice-only assistant bar
    ├── native-android-avatar/
    │   ├── headless/            native Android app (Kotlin, Compose), headless avatar
    │   └── contained/           native Android app (Kotlin, Compose), contained avatar
    ├── native-avatar-agent/     agent setup shared by the avatar examples
    ├── native-ios-avatar/
    │   ├── headless/            native iOS app (Swift, SwiftUI), headless avatar
    │   └── contained/           native iOS app (Swift, SwiftUI), contained avatar
    └── react-native-avatar/
        ├── headless/            React Native app, headless avatar
        ├── contained/           React Native app, contained avatar
        └── voice-only/          React Native app, voice-only assistant bar
```
