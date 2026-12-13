/**
 * Sample React Native App
 * https://github.com/facebook/react-native
 *
 * @format
 */

import { useEffect, useRef, useState } from 'react';
import { Animated, StatusBar, StyleSheet, useColorScheme } from 'react-native';
import { useNavigationContainerRef } from '@react-navigation/native';
import { SafeAreaProvider, SafeAreaView } from 'react-native-safe-area-context';
import { BottomSheetProvider } from '@swmansion/react-native-bottom-sheet';
import { MoreMenu } from './src/components/more-menu';
import { clearThreadId } from './src/components/avatar';
import { Navigation } from './src/components/navigation';
import { VoiceCoachPromo } from './src/components/voice-coach-promo';
import { WorkoutPlanSheet } from './src/components/workout-plan-sheet';

// Let the member see the home screen for a moment before the promo appears.
const PROMO_DELAY_MS = 1500;

function App() {
  const [promoVisible, setPromoVisible] = useState(false);
  const [assistantVisible, setAssistantVisible] = useState(false);
  const [assistantSessionKey, setAssistantSessionKey] = useState(0);
  const sheetVisibleHeight = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    const timeout = setTimeout(() => setPromoVisible(true), PROMO_DELAY_MS);

    return () => clearTimeout(timeout);
  }, []);

  const navigationRef = useNavigationContainerRef();

  const isDarkMode = useColorScheme() === 'dark';

  const closePromo = () => setPromoVisible(false);

  const showAssistant = () => {
    setPromoVisible(false);
    setAssistantVisible(true);
  };

  // Forget the conversation and remount the assistant, so it connects on a new thread.
  const startNewSession = () => {
    clearThreadId();
    setAssistantSessionKey(key => key + 1);
    showAssistant();
  };

  return (
    <SafeAreaProvider>
      <StatusBar barStyle={isDarkMode ? 'light-content' : 'dark-content'} />
      <BottomSheetProvider>
        <SafeAreaView style={styles.container}>
          <Navigation
            navigationRef={navigationRef}
            assistantVisible={assistantVisible}
            assistantSessionKey={assistantSessionKey}
          />
        </SafeAreaView>
        <MoreMenu
          items={[
            {
              label: 'Show avatar',
              disabled: assistantVisible,
              onPress: showAssistant,
            },
            {
              label: 'New avatar session',
              onPress: startNewSession,
            },
          ]}
        />
        <WorkoutPlanSheet visibleHeight={sheetVisibleHeight} />
      </BottomSheetProvider>
      <VoiceCoachPromo
        visible={promoVisible}
        onAccept={showAssistant}
        onDismiss={closePromo}
      />
    </SafeAreaProvider>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
});

export default App;
