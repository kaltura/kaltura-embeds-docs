import '../data/training.dart';

// Why a sheet closed without a save: the member dismissed it, or the app went to the background.
enum DismissReason { member, lifecycle }

class WorkoutPlanRequest {
  const WorkoutPlanRequest({
    required this.plan,
    required this.suggested,
    this.onSave,
    this.onDismiss,
  });

  final Plan plan;
  // True when the agent proposed the plan.
  final bool suggested;
  final void Function(Plan plan, bool edited)? onSave;
  final void Function(DismissReason reason)? onDismiss;
}

typedef WorkoutPlanListener = void Function(WorkoutPlanRequest request);

// Opens the plan sheet from anywhere: the agent's propose_workout_plan tool or the Plan screen.
abstract final class WorkoutPlanBus {
  static final _listeners = <WorkoutPlanListener>{};

  static void open(WorkoutPlanRequest request) {
    for (final listener in _listeners.toList()) {
      listener(request);
    }
  }

  static void Function() subscribe(WorkoutPlanListener listener) {
    _listeners.add(listener);

    return () => _listeners.remove(listener);
  }
}
