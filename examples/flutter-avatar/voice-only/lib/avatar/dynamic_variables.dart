import '../data/training.dart';
import '../state/app_store.dart';

// What the agent knows about the member and where they are in the app. Sent when the session starts,
// and again whenever the screen or the Progress period changes.
Map<String, Object> getDynamicVariables() => {
  'memberName': member.name,
  'goal': member.goal,
  'currentScreen': appStore.tab.label,
  'progressPeriod': appStore.progressPeriod.id,
};
