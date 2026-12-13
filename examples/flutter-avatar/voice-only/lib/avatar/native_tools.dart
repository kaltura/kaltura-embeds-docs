import '../data/training.dart';
import '../state/app_store.dart';

// A client tool call the page forwards from the agent: { id, name, args }.
class ToolCall {
  const ToolCall({required this.id, required this.name, required this.args});

  factory ToolCall.fromJson(Map<String, dynamic> json) => ToolCall(
    id: json['id'] as int,
    name: json['name'] as String,
    args: (json['args'] as Map?)?.cast<String, dynamic>() ?? const {},
  );

  final int id;
  final String name;
  final Map<String, dynamic> args;
}

const destinations = <String, AppTab>{
  'home': AppTab.home,
  'workouts': AppTab.workouts,
  'progress': AppTab.progress,
  'plan': AppTab.plan,
};

const minDuration = 20;
const maxDuration = 90;
const durationStep = 5;
const defaultDuration = 45;

// propose_workout_plan does not wait for the member (Wait for response is off), so the agent keeps talking while the
// sheet is open. When the member saves or dismisses, the app only sends this trigger text; the agent then calls
// get_plan_result to read the decision.
const planDecidedEvent = '[app event] plan_decided';

sealed class PlanDecision {
  const PlanDecision();

  Map<String, Object> toJson();
}

class PlanOpen extends PlanDecision {
  const PlanOpen();

  @override
  Map<String, Object> toJson() => {'status': 'open'};
}

class PlanDismissed extends PlanDecision {
  const PlanDismissed();

  @override
  Map<String, Object> toJson() => {'status': 'dismissed'};
}

class PlanSaved extends PlanDecision {
  const PlanSaved(this.plan, {required this.edited});

  final Plan plan;
  final bool edited;

  @override
  Map<String, Object> toJson() => {
    'status': 'saved',
    'days': plan.days.map((day) => day.name).join(','),
    'time': plan.time,
    'intensity': plan.intensity.name,
    'duration_min': plan.durationMin,
    'rest_day_after': plan.restDayAfter,
    'edited': edited,
  };
}

final _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

// Validates the agent's arguments and turns them into a plan, or returns an error the agent can act on.
({Plan? plan, String? error}) parseProposedPlan(Map<String, dynamic> args) {
  final requested = '${args['days'] ?? ''}'
      .split(',')
      .map((day) => day.trim().toLowerCase())
      .where((day) => day.isNotEmpty)
      .toList();
  final invalidDay = requested
      .where((day) => Day.fromId(day) == null)
      .firstOrNull;

  if (requested.isEmpty || invalidDay != null) {
    final dayIds = Day.values.map((day) => day.name).join(',');

    return (
      plan: null,
      error: 'invalid day "${invalidDay ?? args['days']}"; use $dayIds',
    );
  }

  final time = '${args['time']}';

  if (!_timePattern.hasMatch(time)) {
    return (plan: null, error: 'invalid time "$time"; use HH:MM, 24h');
  }

  final intensity = Intensity.fromId('${args['intensity']}');

  if (intensity == null) {
    final intensityIds = Intensity.values.map((item) => item.name).join(', ');

    return (
      plan: null,
      error: 'invalid intensity "${args['intensity']}"; use $intensityIds',
    );
  }

  final rawDuration = args['duration_min'];
  final duration = (rawDuration is num ? rawDuration : defaultDuration).clamp(
    minDuration,
    maxDuration,
  );
  final restDayAfter = args['rest_day_after'];

  return (
    plan: Plan(
      days: Day.values
          .where((day) => requested.contains(day.name))
          .toList(growable: false),
      time: time,
      intensity: intensity,
      durationMin: (duration / durationStep).round() * durationStep,
      restDayAfter: restDayAfter is bool ? restDayAfter : true,
    ),
    error: null,
  );
}
