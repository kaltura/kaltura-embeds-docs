import { Pressable, StyleSheet, Text, View } from 'react-native';
import {
  NavigationContainerRefWithCurrent,
  ParamListBase,
} from '@react-navigation/native';
import WebView from 'react-native-webview';
import SpeakerIcon from '../../../assets/speaker.svg';
import SpeakerOffIcon from '../../../assets/speaker-off.svg';
import { SpeakingIndicator } from './speaking-indicator';
import { SessionStatus, useAvatar } from './use-avatar';
import { onShouldStartLoadWithRequest } from './webview-security';

const BAR_PADDING = 6;
const FADE_HEIGHT = 24;
const CARD_HEIGHT = 50;
const CARD_PADDING = 16;
const ICON_SIZE = 22;
// Just big enough for the page to play audio. The card covers it.
const WEBVIEW_SIZE = 16;

function getSubtitle(
  status: SessionStatus,
  agentSpeaking: boolean,
  muted: boolean,
) {
  switch (status) {
    case 'connecting':
      return 'Connecting';
    case 'paused':
      return 'Tap to talk';
    case 'connected':
      if (muted) {
        return 'Muted';
      }

      return agentSpeaking ? 'Speaking' : 'Listening';
    case 'disconnected':
      return 'Call ended · tap to reconnect';
  }
}

const accessibilityHints: Record<SessionStatus, string | undefined> = {
  connecting: undefined,
  connected: 'Pauses the assistant',
  paused: 'Resumes the assistant',
  disconnected: 'Connects to the assistant again',
};

type Props = {
  navigationRef: NavigationContainerRefWithCurrent<ParamListBase>;
};

// The voice-only assistant: a native bar above the tab bar on a soft dimmed fade, with a tiny WebView under it that runs the session.
// The session connects as soon as the bar mounts. Tapping the bar pauses and resumes it.
export function VoiceAssistant({ navigationRef }: Props) {
  const {
    source,
    sessionKey,
    webViewRef,
    onMessage,
    status,
    agentSpeaking,
    muted,
    togglePaused,
  } = useAvatar({ navigationRef });

  const SoundIcon = muted ? SpeakerOffIcon : SpeakerIcon;

  return (
    <View style={styles.bar}>
      <View style={styles.scrim} pointerEvents="none" />
      {source && (
        <WebView
          key={sessionKey}
          style={styles.webView}
          ref={webViewRef}
          originWhitelist={['*']}
          onShouldStartLoadWithRequest={onShouldStartLoadWithRequest}
          javaScriptEnabled={true}
          mediaCapturePermissionGrantType="grantIfSameHostElseDeny"
          source={source}
          allowsInlineMediaPlayback={true}
          mediaPlaybackRequiresUserAction={false}
          scrollEnabled={false}
          bounces={false}
          onMessage={onMessage}
        />
      )}
      <Pressable
        accessibilityRole="button"
        accessibilityHint={accessibilityHints[status]}
        style={styles.card}
        onPress={togglePaused}
      >
        <SpeakingIndicator
          speaking={status === 'connected' && !muted && agentSpeaking}
        />
        <View style={styles.text}>
          <Text style={styles.title}>AI assistant</Text>
          <Text style={styles.subtitle}>
            {getSubtitle(status, agentSpeaking, muted)}
          </Text>
        </View>
        <Pressable
          accessibilityRole="button"
          accessibilityLabel={muted ? 'Unmute assistant' : 'Mute assistant'}
          hitSlop={12}
        >
          <SoundIcon width={ICON_SIZE} height={ICON_SIZE} fill="#1C1C1E" />
        </Pressable>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  // Raised above the screens, so the fade can reach over the bottom of their content.
  // It has the screens' background: the bar sits in the tab bar's slot, below the screens, so without it
  // the window shows through (black on iOS).
  bar: {
    zIndex: 1,
    paddingVertical: BAR_PADDING,
    paddingHorizontal: BAR_PADDING * 2,
    backgroundColor: '#F5F5F7',
  },
  // A soft dark fade behind the card, starting a little above the bar, so the card never blends into the content.
  // It lets touches through.
  scrim: {
    position: 'absolute',
    top: -FADE_HEIGHT,
    right: 0,
    bottom: 0,
    left: 0,
    backgroundImage:
      'linear-gradient(to bottom, rgba(0, 0, 0, 0) 0%, rgba(0, 0, 0, 0.12) 45%, rgba(0, 0, 0, 0.2) 100%)',
  },
  webView: {
    position: 'absolute',
    top: BAR_PADDING + (CARD_HEIGHT - WEBVIEW_SIZE) / 2,
    left: BAR_PADDING * 2 + CARD_PADDING,
    width: WEBVIEW_SIZE,
    height: WEBVIEW_SIZE,
  },
  card: {
    flexDirection: 'row',
    alignItems: 'center',
    height: CARD_HEIGHT,
    paddingHorizontal: CARD_PADDING,
    borderRadius: 14,
    borderWidth: 1,
    borderColor: '#E5E5EA',
    backgroundColor: '#fff',
  },
  text: {
    flex: 1,
    marginLeft: 14,
  },
  title: {
    fontSize: 15,
    fontWeight: '600',
    color: '#1C1C1E',
  },
  subtitle: {
    marginTop: 1,
    fontSize: 13,
    color: '#8E8E93',
  },
});
