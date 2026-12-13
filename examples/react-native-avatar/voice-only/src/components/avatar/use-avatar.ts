import { useCallback, useEffect, useRef, useState } from 'react';
import { AppState } from 'react-native';
import WebView, { WebViewMessageEvent } from 'react-native-webview';
import { renderHtml } from './avatar-html';
import { getCurrentScreen, getDynamicVariables } from './dynamic-variables';
import { ToolCall } from './native-tools';
import { useCallTool } from './use-call-tool';
import { useTrackScreenChange } from './use-track-screen-change';
import { getThreadId, setThreadId } from './thread';
import Config from 'react-native-config';
import {
  NavigationContainerRefWithCurrent,
  ParamListBase,
} from '@react-navigation/native';
import { PAGE_BASE_URL } from './webview-security';

type Message =
  | {
      type: 'thread';
      id: string;
    }
  | {
      type: 'error';
      reason: string;
    }
  | { type: 'tool'; tool: ToolCall }
  | { type: 'status'; status: string }
  | { type: 'paused'; paused: boolean }
  | { type: 'agent'; isTalking: boolean };

export type SessionStatus =
  | 'connecting'
  | 'connected'
  | 'paused'
  | 'disconnected';

type UseAvatarProps = {
  navigationRef: NavigationContainerRefWithCurrent<ParamListBase>;
};

export function useAvatar({ navigationRef }: UseAvatarProps) {
  const webViewRef = useRef<WebView<object>>(null);

  // User selection: kept by the app, so every page it mounts starts with it.
  const [isUserPaused, setIsUserPaused] = useState(false);
  // Shown by the mute button and the "Muted" subtitle. Nothing changes it yet: the button has no handler.
  const [muted] = useState(false);

  // Avatar state: what the mounted page reports for its session.
  const [connectionStatus, setConnectionStatus] = useState<string>();
  const [isAvatarPaused, setIsAvatarPaused] = useState(false);
  const [agentSpeaking, setAgentSpeaking] = useState(false);

  // The page mounts the SDK with autoConnect, so each source connects as soon as it loads,
  // on the saved thread (the same conversation) and with the given pause.
  const buildSource = useCallback(
    (paused: boolean) => ({
      html: renderHtml({
        partnerId: Config.PARTNER_ID!,
        widgetId: Config.WIDGET_ID!,
        dynamicVariables: getDynamicVariables(getCurrentScreen(navigationRef)),
        thread: getThreadId(),
        paused,
      }),
      baseUrl: PAGE_BASE_URL,
    }),
    [navigationRef],
  );

  // The page the WebView runs, or undefined when there is no WebView. It is mounted only while the app
  // is in the foreground: the session ends with it.
  const [source, setSource] = useState(() =>
    AppState.currentState !== 'background' ? buildSource(false) : undefined,
  );
  // Bumped to remount the WebView, which a new source with the same html would not do.
  const [sessionKey, setSessionKey] = useState(0);

  const resetAvatarState = useCallback(() => {
    setConnectionStatus(undefined);
    setIsAvatarPaused(false);
    setAgentSpeaking(false);
  }, []);

  const mountSession = useCallback(
    (paused: boolean) => {
      resetAvatarState();
      setSource(buildSource(paused));
      setSessionKey(key => key + 1);
    },
    [buildSource, resetAvatarState],
  );

  const unmountSession = useCallback(() => {
    resetAvatarState();
    setSource(undefined);
  }, [resetAvatarState]);

  useEffect(() => {
    const subscription = AppState.addEventListener('change', state => {
      if (state === 'background') {
        unmountSession();
      } else if (state === 'active' && !source) {
        mountSession(isUserPaused);
      }
    });

    return () => subscription.remove();
  }, [source, isUserPaused, mountSession, unmountSession]);

  const injectJavascript = useCallback((script: string) => {
    webViewRef.current?.injectJavaScript(`${script}; true;`);
  }, []);

  useTrackScreenChange({ navigationRef, injectJavascript });

  const callTool = useCallTool({ injectJavascript, navigationRef });

  const status: SessionStatus =
    connectionStatus === 'disconnecting'
      ? 'disconnected'
      : connectionStatus !== 'connected'
      ? 'connecting'
      : isAvatarPaused
      ? 'paused'
      : 'connected';

  const togglePaused = useCallback(() => {
    switch (status) {
      case 'connected':
        setIsUserPaused(true);
        injectJavascript('window.onPausedChange?.(true)');
        break;
      case 'paused':
        setIsUserPaused(false);
        injectJavascript('window.onPausedChange?.(false)');
        break;
      case 'disconnected':
        // The call ended and the user tapped to talk again: mount a new page, running.
        setIsUserPaused(false);
        mountSession(false);
        break;
    }
  }, [injectJavascript, mountSession, status]);

  const handleMessage = useCallback(
    (event: WebViewMessageEvent) => {
      try {
        const message = JSON.parse(event.nativeEvent.data) as Message;

        // The payloads carry the member's context and tool arguments, so keep them out of release logs.
        if (__DEV__) console.log('Avatar | Received Message - ', message);

        switch (message.type) {
          case 'thread': {
            // Persist only: updating the source here would reload the live WebView
            setThreadId(message.id);
            break;
          }
          case 'error': {
            console.error('Avatar |', message.reason);
            break;
          }
          case 'tool': {
            callTool(message.tool);
            break;
          }
          case 'status': {
            setConnectionStatus(message.status);
            break;
          }
          case 'paused': {
            setIsAvatarPaused(message.paused);
            break;
          }
          case 'agent': {
            setAgentSpeaking(message.isTalking);
            break;
          }
        }
      } catch (error) {
        if (__DEV__) console.log('Avatar | Unknown Message', error);
      }
    },
    [callTool],
  );

  return {
    source,
    sessionKey,
    webViewRef,
    onMessage: handleMessage,
    status,
    agentSpeaking,
    muted,
    togglePaused,
  };
}
