import { useEffect, useRef } from 'react';
import { Animated, StyleSheet, View } from 'react-native';
import { BRAND } from '../../theme';

const DOT_COUNT = 5;
const DOT_SIZE = 3;
const MAX_SCALE = 4;
const STEP_DURATION = 220;
const STAGGER = 90;

type Props = {
  speaking: boolean;
};

// A row of dots that turns into a bouncing equalizer while the agent speaks.
export function SpeakingIndicator({ speaking }: Props) {
  const values = useRef(
    Array.from({ length: DOT_COUNT }, () => new Animated.Value(0)),
  ).current;

  useEffect(() => {
    if (!speaking) {
      return;
    }

    const animation = Animated.loop(
      Animated.stagger(
        STAGGER,
        values.map(value =>
          Animated.sequence([
            Animated.timing(value, {
              toValue: 1,
              duration: STEP_DURATION,
              useNativeDriver: true,
            }),
            Animated.timing(value, {
              toValue: 0,
              duration: STEP_DURATION,
              useNativeDriver: true,
            }),
          ]),
        ),
      ),
    );

    animation.start();

    return () => {
      animation.stop();
      values.forEach(value => value.setValue(0));
    };
  }, [speaking, values]);

  return (
    <View style={styles.row}>
      {values.map((value, index) => (
        <Animated.View
          key={index}
          style={[
            styles.dot,
            {
              transform: [
                {
                  scaleY: value.interpolate({
                    inputRange: [0, 1],
                    outputRange: [1, MAX_SCALE],
                  }),
                },
              ],
            },
          ]}
        />
      ))}
    </View>
  );
}

const styles = StyleSheet.create({
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: DOT_SIZE,
    height: DOT_SIZE * MAX_SCALE,
  },
  dot: {
    width: DOT_SIZE,
    height: DOT_SIZE,
    borderRadius: DOT_SIZE / 2,
    backgroundColor: BRAND,
  },
});
