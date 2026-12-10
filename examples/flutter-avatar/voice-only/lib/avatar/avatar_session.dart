import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../config.dart';
import '../state/app_store.dart';
import '../utils/storage.dart';
import 'avatar_html.dart';
import 'dynamic_variables.dart';
import 'native_tools.dart';
import 'tool_runner.dart';

enum SessionStatus { connecting, connected, paused, disconnected }

// Runs one avatar session in a WebView and mirrors its state for the assistant bar.
// The session connects as soon as this is created (the page mounts the SDK with autoConnect).
class AvatarSession extends ChangeNotifier {
  AvatarSession() {
    _tools = ToolRunner(respond: _respond, tellAgent: _tellAgent);
    _controller = _createController();
    appStore.addListener(_sendDynamicVariablesIfChanged);
  }

  late final ToolRunner _tools;
  late WebViewController _controller;
  // The dynamic variables the page has, to send only changes.
  late String _lastSentVariables;

  String? _connectionStatus;
  // Mirrors the SDK's paused state, as the page reports it.
  bool _paused = false;
  // The member's own mute choice, independent of pause (the SDK also mutes the mic while paused).
  bool _muted = false;
  bool _agentSpeaking = false;

  // A new controller per page load: the widget that shows it is keyed on it, so a reconnect remounts the WebView.
  WebViewController get controller => _controller;
  bool get muted => _muted;
  bool get agentSpeaking => _agentSpeaking;

  SessionStatus get status {
    if (_connectionStatus == 'disconnecting') {
      return SessionStatus.disconnected;
    }

    if (_connectionStatus != 'connected') {
      return SessionStatus.connecting;
    }

    return _paused ? SessionStatus.paused : SessionStatus.connected;
  }

  void togglePaused() {
    switch (status) {
      case SessionStatus.connected:
        _runJavaScript('window.onPausedChange?.(true)');
      case SessionStatus.paused:
        _runJavaScript('window.onPausedChange?.(false)');
      case SessionStatus.disconnected:
        // The agent ended the call: load a fresh page, which connects again on the saved thread.
        _connectionStatus = null;
        _paused = false;
        _agentSpeaking = false;
        _controller = _createController();
        notifyListeners();
      case SessionStatus.connecting:
        break;
    }
  }

  void toggleMuted() {
    _muted = !_muted;
    notifyListeners();
    _runJavaScript('window.onMutedChange?.($_muted)');
  }

  @override
  void dispose() {
    appStore.removeListener(_sendDynamicVariablesIfChanged);
    super.dispose();
  }

  WebViewController _createController() {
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

    // The page logs the member's context, so keep its console out of release logs.
    if (kDebugMode) {
      controller.setOnConsoleMessage(
        (message) => debugPrint('Avatar | ${message.message}'),
      );
    }

    final variables = getDynamicVariables();

    _lastSentVariables = jsonEncode(variables);

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..addJavaScriptChannel(
        bridgeName,
        onMessageReceived: (message) {
          // Ignore a page that is going away after a reconnect.
          if (identical(controller, _controller)) {
            _handleMessage(message.message);
          }
        },
      )
      // An https base URL makes the page a secure context, so it may use the microphone.
      ..loadHtmlString(
        renderHtml(
          partnerId: int.parse(partnerId),
          widgetId: widgetId,
          dynamicVariables: variables,
          // The saved thread resumes the previous conversation.
          thread: ThreadStorage.read(),
          muted: _muted,
        ),
        baseUrl: 'https://example.com',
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
        // Persist only: the page already runs on this thread.
        ThreadStorage.save(id);
      case {'type': 'error', 'reason': final reason}:
        debugPrint('Avatar | Error: $reason');
      case {'type': 'tool', 'tool': final Map<String, dynamic> tool}:
        _tools.run(ToolCall.fromJson(tool));
      case {'type': 'status', 'status': final String status}:
        _connectionStatus = status;
        notifyListeners();
      case {'type': 'paused', 'paused': final bool paused}:
        _paused = paused;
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
        .runJavaScript('$script; true;')
        .catchError(
          (Object error) => debugPrint('Avatar | runJavaScript failed: $error'),
        );
  }
}
