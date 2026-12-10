import 'dart:convert';

// The JavaScript channel the page posts its messages to: window.FlutterBridge.postMessage(json).
const bridgeName = 'FlutterBridge';

// A JSON value is a valid JavaScript literal. Escaping "<" keeps a value from closing the page's <script> tag.
String toScript(Object? value) => jsonEncode(value).replaceAll('<', '\\u003c');

// The page only plays the agent's voice: the WebView is tiny and hidden behind the native assistant bar,
// and all the UI (status, speaking indicator, pause and mute) is drawn in Flutter.
String renderHtml({
  required int partnerId,
  required String widgetId,
  required Map<String, Object> dynamicVariables,
  required String? thread,
  required bool muted,
}) {
  final context = thread == null
      ? 'undefined'
      : "{ type: 'thread', threadId: ${toScript(thread)} }";

  return '''
<!DOCTYPE html>
<html>
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no" />
    <style>
      html, body { margin: 0; padding: 0; width: 100%; height: 100%; overflow: hidden; background: transparent; }
      #avatar-root { position: fixed; top: 0; left: 0; width: 100%; height: 100%; }
    </style>
  </head>
  <body>
    <div id="avatar-root"></div>
    <script type="module">
      let avatar = null;
      let instance = null;
      // User selection: what the user chose in the app. Kept across sessions, so a new session gets it too.
      let isUserPaused = false;
      let isUserMuted = ${toScript(muted)};

      // Avatar state: what the SDK reports. The SDK resets it when a session ends, and mutes the mic while paused.
      let isAvatarConnected = false;
      let isAvatarPaused = false;

      let dynamicVariables = ${toScript(dynamicVariables)};
      let nextToolCallId = 0;

      const pendingToolCalls = new Map();

      function postMessage(message) {
        window.$bridgeName.postMessage(JSON.stringify(message));
      }

      // native -> page: the user's selection.
      function handlePausedChange(isPaused) {
        console.log('WebView | onPausedChange', isPaused);

        isUserPaused = isPaused;

        if (isPaused) {
          avatar?.pause();
        } else {
          avatar?.resume();
        }
      }

      function handleMutedChange(isMuted) {
        console.log('WebView | onMutedChange', isMuted);

        isUserMuted = isMuted;

        if (isMuted) {
          avatar?.mute();
        } else {
          avatar?.unmute();
        }
      }

      // A new session starts running and unmuted. Mute before pause, so the pause keeps it.
      function restoreUserSelection() {
        if (isUserMuted) {
          avatar?.mute();
        }

        if (isUserPaused) {
          avatar?.pause();
        }
      }

      // SDK -> page: the avatar state.
      function handleAvatarConnectionChange(status) {
        isAvatarConnected = status === 'connected';
        postMessage({ type: 'status', status });

        if (isAvatarConnected) {
          restoreUserSelection();
        }
      }

      function handleAvatarPausedChange(isPaused) {
        isAvatarPaused = isPaused;
        postMessage({ type: 'paused', paused: isPaused });

        // On resume, the SDK restores the mute it had before the pause, so re-apply the user's.
        if (isAvatarConnected && !isPaused && isUserMuted) {
          avatar?.mute();
        }
      }

      function callTool(name, args = {}) {
        return new Promise((resolve, reject) => {
          const id = ++nextToolCallId;

          console.log('WebView | tool call', JSON.stringify({ id, name, args }));

          pendingToolCalls.set(id, { resolve, reject });
          postMessage({ type: 'tool', tool: { id, name, args } });
        });
      }

      function handleToolResult({ id, data, error }) {
        const pending = pendingToolCalls.get(id);

        if (!pending) {
          return;
        }

        pendingToolCalls.delete(id);

        if (error) {
          pending.reject(new Error(error));

          console.log('WebView | tool call error', error);
        } else {
          pending.resolve(data);

          console.log('WebView | tool call result', JSON.stringify(data));
        }
      }

      function handleScreenChanged(next) {
        dynamicVariables = next;

        if (!instance) {
          return;
        }
        console.log('WebView | onScreenChanged', JSON.stringify(next));

        avatar.updateDynamicVariables(next);
      }

      // native -> agent: send text as if typed; the agent answers by voice. Used for "[app event] ..." messages.
      function handleAgentText(text) {
        if (!instance || !isAvatarConnected || document.hidden) {
          console.log('WebView | askViaText skipped, no live session');

          return;
        }
        console.log('WebView | askViaText', text);

        avatar.askViaText(text);
      }

      async function fetchAvatar() {
        if (avatar) {
          return avatar;
        }

        try {
          const { embeds } = await import('https://unisphere.nvp1.ovp.kaltura.com/v1/loader/index.esm.js');
          const { apis } = await embeds.workspace({
            apis: ['genieAvatar'],
            session: {
              widgetId: ${toScript(widgetId)},
              partnerId: ${toScript(partnerId)},
            },
          });

          avatar = apis.genieAvatar;

          return avatar;
        } catch (error) {
          postMessage({
            type: 'error',
            reason: 'Unable to fetch Avatar: ' + (error && error.message || error),
          });
        }
      }

      function mountAvatar(avatar) {
        const context = $context;

        return avatar.headless({
          elementId: 'avatar-root',
          autoConnect: true,
          connect: {
            dynamicVariables,
            context,
            onThreadIdChange: (id) => postMessage({ type: 'thread', id: id }),
          },
        });
      }

      function resumeSession() {
        if (!avatar) {
          return;
        }
        console.log('WebView | resuming session');

        instance = mountAvatar(avatar);
      }

      function endSession() {
        if (!instance) {
          return;
        }
        console.log('WebView | ending session');

        // Before remove(): nothing is synced to a session that is going away.
        isAvatarConnected = false;
        instance.remove();
        instance = null;
      }

      function handleVisibilityChange() {
        if (document.hidden) {
          endSession();
        } else {
          resumeSession();
        }
      }

      function handleError(error) {
        postMessage({ type: 'error', reason: error.message });
      }

      function handleUnhandledRejection(error) {
        postMessage({ type: 'error', reason: String(error.reason.message || error.reason) });
      }

      async function initAvatar() {
        console.log('WebView | creating session, screen:', ${toScript(dynamicVariables['currentScreen'])}, 'thread:', ${toScript(thread)});

        try {
          const avatar = await fetchAvatar();

          avatar.connectionStatus.onChanges(handleAvatarConnectionChange, { replayLastValue: true });
          // isPaused and agentData are not in the public docs: subscribe only if this SDK version has them.
          avatar.isPaused?.onChanges((paused) => handleAvatarPausedChange(Boolean(paused)), { replayLastValue: true });

          avatar.agentData?.onChanges((data) => {
            postMessage({ type: 'agent', isTalking: Boolean(data && data.isTalking) });
          }, { replayLastValue: true });

          avatar.registerClientTools({
            get_training_summary: (args) => callTool('get_training_summary', args),
            go_to: (args) => callTool('go_to', args),
            propose_workout_plan: (args) => callTool('propose_workout_plan', args),
            get_plan_result: (args) => callTool('get_plan_result', args),
          });

          instance = mountAvatar(avatar);
        } catch (error) {
          postMessage({ type: 'error', reason: error.message });
        }
      }

      function attachEvents() {
        document.addEventListener('visibilitychange', handleVisibilityChange);
        window.addEventListener('error', handleError);
        window.addEventListener('unhandledrejection', handleUnhandledRejection);
      }

      function exposeGlobals() {
        window.onScreenChanged = handleScreenChanged;
        window.onToolResult = handleToolResult;
        window.onAgentText = handleAgentText;
        window.onMutedChange = handleMutedChange;
        window.onPausedChange = handlePausedChange;
      }

      attachEvents();
      exposeGlobals();
      initAvatar();
    </script>
  </body>
</html>
''';
}
