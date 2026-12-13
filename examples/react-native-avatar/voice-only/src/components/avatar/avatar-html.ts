import { DynamicVariables } from './dynamic-variables';

type Variables = {
  partnerId: string;
  dynamicVariables: DynamicVariables;
  thread: string | undefined;
  widgetId: string;
  paused: boolean;
};

// A JSON value is a valid JavaScript literal. Escaping "<" keeps a value from closing the page's <script> tag.
function toScript(value: unknown) {
  return JSON.stringify(value).replace(/</g, '\\u003c');
}

// The page only plays the agent's voice: the WebView is tiny and hidden behind the native assistant bar,
// and all the UI (status, speaking indicator and pause) is drawn in React Native.
// The app owns the session: it unmounts the page in the background and mounts a new one with the saved thread and pause.
export function renderHtml({
  partnerId,
  dynamicVariables,
  thread,
  widgetId,
  paused,
}: Variables) {
  return `
    <!DOCTYPE html>
    <html>
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no" />
        <style>
          html, body { margin: 0; padding: 0; width: 100%; height: 100%; overflow: hidden; background: transparent; }
          #avatar-root { position: fixed; top: 0; left:0; width: 100%; height: 100%; }
        </style>
      </head>
      <body>
        <div id="avatar-root"></div>
        <script type='module'>
          // The page logs the member's context, so it logs only in debug builds.
          const log = ${__DEV__ ? 'console.log.bind(console)' : '() => {}'};
          let avatar = null;
          let instance = null;
          // User selection: what the user chose in the app, passed in by the app when it mounts the page.
          let isUserPaused = ${toScript(paused)};

          // Avatar state: what the SDK reports.
          let isAvatarConnected = false;
          let isAvatarPaused = false;

          let dynamicVariables = ${toScript(dynamicVariables)};
          const threadId = ${toScript(thread ?? null)};
          let nextToolCallId = 0;

          const pendingToolCalls = new Map();

          function postMessage(message) {
            window.ReactNativeWebView.postMessage(JSON.stringify(message))
          }

          // native -> page: the user's selection.
          function handlePausedChange(isPaused) {
            log('WebView | onPausedChange', isPaused);

            isUserPaused = isPaused;

            if (isPaused) {
              avatar?.pause();
            } else {
              avatar?.resume();
            }
          }

          // SDK -> page: the avatar state.
          function handleAvatarConnectionChange(status) {
            isAvatarConnected = status === 'connected';
            postMessage({ type: 'status', status });

            // A new session starts running: apply the user's pause.
            if (isAvatarConnected && isUserPaused) {
              avatar?.pause();
            }
          }

          function handleAvatarPausedChange(isPaused) {
            isAvatarPaused = isPaused;
            postMessage({ type: 'paused', paused: isPaused });
          }

          function callTool(name, args = {}) {
            return new Promise((resolve, reject) => {
              const id = ++nextToolCallId;

              log('WebView | tool call', JSON.stringify({ id, name, args }));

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

              log('WebView | tool call error', error);
            } else {
              pending.resolve(data);

              log('WebView | tool call result', data);
            }
          }

          function handleScreenChanged(next) {
            dynamicVariables = next;

            if (!instance) {
              return;
            }
            log('WebView | onScreenChanged', JSON.stringify(next));

            avatar.updateDynamicVariables(next);
          }

          // native -> agent: send text as if typed; the agent answers by voice. Used for "[app event] ..." messages.
          function handleAgentText(text) {
            if (!instance || !isAvatarConnected) {
              log('WebView | askViaText skipped, no live session');

              return;
            }
            log('WebView | askViaText', text);

            avatar.askViaText(text);
          }

          async function fetchAvatar() {
            if (avatar) {
              return avatar;
            }

            try {
              const { embeds } = await import('https://unisphere.nvp1.ovp.kaltura.com/v1/loader/index.esm.js');
              const { destroy, apis } = await embeds.workspace({
                apis: ['genieAvatar'],
                session: {
                  widgetId: ${toScript(widgetId)},
                  partnerId: ${toScript(Number(partnerId))},
                },
              });

              avatar = apis.genieAvatar

              return avatar;
            } catch (error) {
              postMessage({
                type: 'error',
                reason: 'Unable to fetch Avatar: ' + (error && error.message || error),
              });
            }
          }

          function mountAvatar(avatar) {
            return avatar.headless({
              elementId: 'avatar-root',
              autoConnect: true,
              connect: {
                dynamicVariables,
                context: threadId ? { type: 'thread', threadId } : undefined,
                onThreadIdChange: (id) => postMessage({ type: 'thread', id }),
              },
            });
          }

          function handleError(error) {
            postMessage({ type: 'error', reason: error.message });
          }

          function handleUnhandledRejection(error) {
            postMessage({ type: 'error', reason: String(error.reason.message || error.reason) });
          }

          async function initAvatar() {
            log('WebView | creating session, screen:', ${toScript(
              dynamicVariables.currentScreen,
            )}, 'thread:', threadId, 'paused:', isUserPaused)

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
            window.addEventListener('error', handleError);
            window.addEventListener('unhandledrejection', handleUnhandledRejection);
          }

          function exposeGlobals() {
            window.onScreenChanged = handleScreenChanged;
            window.onToolResult = handleToolResult;
            window.onAgentText = handleAgentText;
            window.onPausedChange = handlePausedChange;
          }

          attachEvents();
          exposeGlobals();
          initAvatar();
        </script>
      </body>
    </html>
  `;
}
