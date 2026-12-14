import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../config.dart';
import '../state/app_store.dart';
import 'avatar_html.dart';
import 'dynamic_variables.dart';
import 'native_tools.dart';
import 'thread.dart';
import 'tool_runner.dart';

enum SessionStatus { connecting, connected, paused, disconnected }

// The page is loaded from an HTML string with this base URL. An https base URL makes the page a secure context, so it
// may use the microphone. It is the only page the WebView may show: the bridge and the microphone belong to it alone.
const pageBaseUrl = 'https://avatar.example';

bool _isAvatarPage(String url) {
  final page = Uri.parse(pageBaseUrl);
  final uri = Uri.tryParse(url);

  return url == 'about:blank' ||
      (uri != null && uri.scheme == page.scheme && uri.host == page.host);
}

// Runs the avatar session in a WebView and mirrors its state for the assistant bar.
// The session connects as soon as a page is mounted (the page mounts the SDK with autoConnect).
// The app owns the session: it unmounts the page in the background and mounts a new one, with the saved thread
// (the same conversation) and the user's pause, when the app comes back.
class AvatarSession extends ChangeNotifier {
  AvatarSession() {
    _tools = ToolRunner(respond: _respond, tellAgent: _tellAgent);
    _lifecycle = AppLifecycleListener(onStateChange: _handleLifecycleChange);

    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.paused) {
      _controller = _createController(paused: false);
    }

    appStore.addListener(_sendDynamicVariablesIfChanged);
  }

  late final ToolRunner _tools;
  late final AppLifecycleListener _lifecycle;
  // The page the WebView runs, or null when there is no WebView. A new controller per page: the widget that shows
  // it is keyed on it, so each new page remounts the WebView.
  WebViewController? _controller;
  // The dynamic variables the page has, to send only changes.
  String _lastSentVariables = '';

  // User selection: kept by the app, so every page it mounts starts with it.
  bool _isUserPaused = false;

  // Avatar state: what the mounted page reports for its session.
  String? _connectionStatus;
  bool _isAvatarPaused = false;
  bool _agentSpeaking = false;

  WebViewController? get controller => _controller;
  // Shown by the mute button and the "Muted" subtitle. Nothing changes it yet: the button has no action.
  bool get muted => false;
  bool get agentSpeaking => _agentSpeaking;

  SessionStatus get status {
    if (_connectionStatus == 'disconnecting') {
      return SessionStatus.disconnected;
    }

    if (_connectionStatus != 'connected') {
      return SessionStatus.connecting;
    }

    return _isAvatarPaused ? SessionStatus.paused : SessionStatus.connected;
  }

  void togglePaused() {
    switch (status) {
      case SessionStatus.connected:
        _isUserPaused = true;
        _runJavaScript('window.onPausedChange?.(true)');
      case SessionStatus.paused:
        _isUserPaused = false;
        _runJavaScript('window.onPausedChange?.(false)');
      case SessionStatus.disconnected:
        // The call ended and the user tapped to talk again: mount a new page, running.
        _isUserPaused = false;
        _mountSession(paused: false);
      case SessionStatus.connecting:
        break;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    appStore.removeListener(_sendDynamicVariablesIfChanged);
    _unloadPage();
    super.dispose();
  }

  void _handleLifecycleChange(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _unmountSession();
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      _mountSession(paused: _isUserPaused);
    }
  }

  void _resetAvatarState() {
    _connectionStatus = null;
    _isAvatarPaused = false;
    _agentSpeaking = false;
  }

  void _mountSession({required bool paused}) {
    _resetAvatarState();
    _unloadPage();
    _controller = _createController(paused: paused);
    notifyListeners();
  }

  void _unmountSession() {
    _resetAvatarState();
    _unloadPage();
    _controller = null;
    notifyListeners();
  }

  // The native WebView belongs to the controller, not to the widget that shows it, so dropping the controller would
  // leave the page (and its session and audio) running until it is garbage collected. Unload it instead.
  void _unloadPage() {
    _controller
        ?.loadHtmlString('<html></html>')
        .catchError(
          (Object error) => debugPrint('Avatar | unload failed: $error'),
        );
  }

  WebViewController _createController({required bool paused}) {
    final PlatformWebViewControllerCreationParams params =
        WebViewPlatform.instance is WebKitWebViewPlatform
        ? WebKitWebViewControllerCreationParams(
            allowsInlineMediaPlayback: true,
            mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
          )
        : const PlatformWebViewControllerCreationParams();

    final controller = WebViewController.fromPlatformCreationParams(
      params,
      onPermissionRequest: _handlePermissionRequest,
    );

    final platform = controller.platform;

    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
      AndroidWebViewController.enableDebugging(kDebugMode);
    } else if (platform is WebKitWebViewController) {
      platform.setInspectable(kDebugMode);
    }

    // Forwards the page's console to the app's log, in release builds too, so a release build can be debugged.
    // The page logs the member's context: see the README's Security section.
    controller.setOnConsoleMessage(
      (message) => debugPrint('Avatar | ${message.message}'),
    );

    final variables = getDynamicVariables();

    _lastSentVariables = jsonEncode(variables);

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      // Keeps the WebView on the avatar page: any other top-level navigation (a link, a redirect) is blocked, so
      // another site never gets the bridge or the microphone. Frames inside the page (the SDK's own) load as usual.
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              !request.isMainFrame || _isAvatarPage(request.url)
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
        ),
      )
      ..addJavaScriptChannel(
        bridgeName,
        onMessageReceived: (message) {
          // Ignore a page that is going away.
          if (identical(controller, _controller)) {
            _handleMessage(message.message);
          }
        },
      )
      ..loadHtmlString(
        renderHtml(
          partnerId: int.parse(partnerId),
          widgetId: widgetId,
          dynamicVariables: variables,
          // The saved thread resumes the conversation.
          thread: getThreadId(),
          paused: paused,
        ),
        baseUrl: pageBaseUrl,
      );

    return controller;
  }

  // The page asks for the microphone when the session connects. Grant only that, and on Android only once the
  // app itself holds the permission (iOS shows its own prompt, with NSMicrophoneUsageDescription).
  Future<void> _handlePermissionRequest(
    WebViewPermissionRequest request,
  ) async {
    if (!request.types.contains(WebViewPermissionResourceType.microphone)) {
      await request.deny();

      return;
    }

    if (Platform.isAndroid &&
        !await Permission.microphone.request().isGranted) {
      await request.deny();

      return;
    }

    await request.grant();
  }

  void _handleMessage(String data) {
    final Map<String, dynamic> message;

    try {
      message = jsonDecode(data) as Map<String, dynamic>;
    } catch (error) {
      debugPrint('Avatar | Unknown Message $error');

      return;
    }

    debugPrint('Avatar | Received Message - $message');

    switch (message) {
      case {'type': 'thread', 'id': final String id}:
        // Save only: the page already runs on this thread.
        setThreadId(id);
      case {'type': 'error', 'reason': final reason}:
        debugPrint('Avatar | Error: $reason');
      case {'type': 'tool', 'tool': final Map<String, dynamic> tool}:
        _tools.run(ToolCall.fromJson(tool));
      case {'type': 'status', 'status': final String status}:
        _connectionStatus = status;
        notifyListeners();
      case {'type': 'paused', 'paused': final bool paused}:
        _isAvatarPaused = paused;
        notifyListeners();
      case {'type': 'agent', 'isTalking': final bool isTalking}:
        _agentSpeaking = isTalking;
        notifyListeners();
      default:
        debugPrint('Avatar | Unknown Message $message');
    }
  }

  void _respond(Map<String, Object?> result) =>
      _runJavaScript('window.onToolResult?.(${jsonEncode(result)})');

  void _tellAgent(String text) =>
      _runJavaScript('window.onAgentText?.(${jsonEncode(text)})');

  void _sendDynamicVariablesIfChanged() {
    final variables = jsonEncode(getDynamicVariables());

    if (variables == _lastSentVariables) {
      return;
    }

    _lastSentVariables = variables;
    _runJavaScript('window.onScreenChanged?.($variables)');
  }

  void _runJavaScript(String script) {
    _controller
        ?.runJavaScript('$script; true;')
        .catchError(
          (Object error) => debugPrint('Avatar | runJavaScript failed: $error'),
        );
  }
}
