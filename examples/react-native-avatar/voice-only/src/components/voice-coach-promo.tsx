import { Modal, Pressable, StyleSheet, Text, View } from 'react-native';
import MicIcon from '../../assets/mic.svg';
import { BRAND, BRAND_PRESSED, BRAND_TINT } from '../theme';

const HERO_ICON_SIZE = 40;

const benefits = [
  'Ask about your workouts, hands-free',
  'A weekly plan built around you',
  'Check-ins that keep you on track',
];

type Props = {
  visible: boolean;
  onAccept: () => void;
  onDismiss: () => void;
};

export function VoiceCoachPromo({ visible, onAccept, onDismiss }: Props) {
  return (
    <Modal
      visible={visible}
      transparent
      animationType="fade"
      statusBarTranslucent
      navigationBarTranslucent
      onRequestClose={onDismiss}
    >
      <View style={styles.backdrop}>
        <View style={styles.card}>
          <View style={styles.hero}>
            <View style={styles.heroBadge}>
              <MicIcon
                width={HERO_ICON_SIZE}
                height={HERO_ICON_SIZE}
                fill={BRAND}
              />
            </View>
          </View>

          <View style={styles.body}>
            <Text style={styles.title}>Your coach, always on.</Text>
            <Text style={styles.subtitle}>
              Talk to a personal voice coach that knows your training, without
              typing a word.
            </Text>

            <View style={styles.list}>
              {benefits.map(benefit => (
                <View key={benefit} style={styles.listItem}>
                  <Text style={styles.bullet}>•</Text>
                  <Text style={styles.listText}>{benefit}</Text>
                </View>
              ))}
            </View>

            <Text style={styles.price}>
              Plans starting at just{' '}
              <Text style={styles.priceValue}>$9 a month</Text>
            </Text>

            <Pressable
              accessibilityRole="button"
              style={({ pressed }) => [
                styles.button,
                styles.primaryButton,
                pressed && styles.primaryButtonPressed,
              ]}
              onPress={onAccept}
            >
              <Text style={styles.primaryButtonText}>See how it works</Text>
            </Pressable>

            <Pressable
              accessibilityRole="button"
              style={({ pressed }) => [
                styles.button,
                styles.secondaryButton,
                pressed && styles.secondaryButtonPressed,
              ]}
              onPress={onDismiss}
            >
              <Text style={styles.secondaryButtonText}>Not now</Text>
            </Pressable>
          </View>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  backdrop: {
    flex: 1,
    justifyContent: 'center',
    paddingHorizontal: 12,
    backgroundColor: 'rgba(0, 0, 0, 0.35)',
  },
  card: {
    borderRadius: 16,
    backgroundColor: '#fff',
    overflow: 'hidden',
  },
  hero: {
    alignItems: 'center',
    justifyContent: 'center',
    height: 140,
    backgroundColor: BRAND,
  },
  heroBadge: {
    alignItems: 'center',
    justifyContent: 'center',
    width: 80,
    height: 80,
    borderRadius: 40,
    backgroundColor: BRAND_TINT,
  },
  body: {
    padding: 20,
  },
  title: {
    fontSize: 24,
    fontWeight: '600',
    color: '#1C1C1E',
  },
  subtitle: {
    marginTop: 8,
    fontSize: 15,
    lineHeight: 21,
    color: '#3A3A3C',
  },
  list: {
    marginTop: 12,
  },
  listItem: {
    flexDirection: 'row',
    marginTop: 4,
  },
  bullet: {
    width: 18,
    fontSize: 15,
    lineHeight: 21,
    color: '#3A3A3C',
  },
  listText: {
    flex: 1,
    fontSize: 15,
    lineHeight: 21,
    color: '#3A3A3C',
  },
  price: {
    marginTop: 16,
    fontSize: 15,
    color: '#3A3A3C',
  },
  priceValue: {
    fontSize: 18,
    fontWeight: '700',
    color: '#1C1C1E',
  },
  button: {
    alignItems: 'center',
    justifyContent: 'center',
    height: 44,
    borderRadius: 22,
  },
  primaryButton: {
    marginTop: 20,
    backgroundColor: BRAND,
  },
  primaryButtonPressed: {
    backgroundColor: BRAND_PRESSED,
  },
  primaryButtonText: {
    fontSize: 16,
    fontWeight: '600',
    color: '#fff',
  },
  secondaryButton: {
    marginTop: 12,
    borderWidth: 1,
    borderColor: BRAND,
  },
  secondaryButtonPressed: {
    backgroundColor: BRAND_TINT,
  },
  secondaryButtonText: {
    fontSize: 16,
    fontWeight: '600',
    color: BRAND,
  },
});
