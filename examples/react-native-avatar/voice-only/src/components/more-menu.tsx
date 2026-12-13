import { useState } from 'react';
import { Modal, Pressable, StyleSheet, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import MoreIcon from '../../assets/more.svg';

const EDGE = 12;
const BUTTON_SIZE = 40;
const ICON_SIZE = 24;

export type MoreMenuItem = {
  label: string;
  disabled?: boolean;
  onPress: () => void;
};

type Props = {
  items: MoreMenuItem[];
};

// A "more" button in the top right corner of the app, with a dropdown of actions.
export function MoreMenu({ items }: Props) {
  const [open, setOpen] = useState(false);
  const insets = useSafeAreaInsets();

  const top = insets.top + EDGE / 2;
  const right = insets.right + EDGE;

  const close = () => setOpen(false);

  const handleItemPress = (item: MoreMenuItem) => {
    close();
    item.onPress();
  };

  return (
    <>
      <Pressable
        accessibilityRole="button"
        accessibilityLabel="More options"
        style={({ pressed }) => [
          styles.button,
          { top, right },
          pressed && styles.buttonPressed,
        ]}
        onPress={() => setOpen(true)}
      >
        <MoreIcon width={ICON_SIZE} height={ICON_SIZE} fill="#1C1C1E" />
      </Pressable>

      <Modal
        visible={open}
        transparent
        animationType="fade"
        statusBarTranslucent
        navigationBarTranslucent
        onRequestClose={close}
      >
        <Pressable style={styles.backdrop} onPress={close}>
          <View style={[styles.menu, { top: top + BUTTON_SIZE, right }]}>
            {items.map(item => (
              <Pressable
                key={item.label}
                accessibilityRole="menuitem"
                accessibilityState={{ disabled: item.disabled }}
                disabled={item.disabled}
                style={({ pressed }) => [
                  styles.item,
                  pressed && styles.itemPressed,
                ]}
                onPress={() => handleItemPress(item)}
              >
                <Text
                  style={[styles.itemText, item.disabled && styles.disabled]}
                >
                  {item.label}
                </Text>
              </Pressable>
            ))}
          </View>
        </Pressable>
      </Modal>
    </>
  );
}

const styles = StyleSheet.create({
  button: {
    position: 'absolute',
    alignItems: 'center',
    justifyContent: 'center',
    width: BUTTON_SIZE,
    height: BUTTON_SIZE,
    borderRadius: BUTTON_SIZE / 2,
  },
  buttonPressed: {
    backgroundColor: 'rgba(0, 0, 0, 0.06)',
  },
  backdrop: {
    flex: 1,
  },
  menu: {
    position: 'absolute',
    minWidth: 180,
    paddingVertical: 6,
    borderRadius: 12,
    backgroundColor: '#fff',
    elevation: 8,
    shadowColor: '#000',
    shadowOpacity: 0.15,
    shadowRadius: 12,
    shadowOffset: { width: 0, height: 4 },
  },
  item: {
    paddingHorizontal: 16,
    paddingVertical: 12,
  },
  itemPressed: {
    backgroundColor: '#F2F2F7',
  },
  itemText: {
    fontSize: 16,
    color: '#1C1C1E',
  },
  disabled: {
    color: '#C7C7CC',
  },
});
