// Sample training data for the demo member. Ids match what the agent sends and reads.

enum Period {
  thisWeek('this_week', 'This week'),
  lastWeek('last_week', 'Last week'),
  last4Weeks('last_4_weeks', 'Last 4 weeks');

  const Period(this.id, this.label);

  final String id;
  final String label;

  static Period? fromId(String id) {
    for (final period in values) {
      if (period.id == id) {
        return period;
      }
    }

    return null;
  }
}

enum Day {
  mon('Mon'),
  tue('Tue'),
  wed('Wed'),
  thu('Thu'),
  fri('Fri'),
  sat('Sat'),
  sun('Sun');

  const Day(this.label);

  final String label;

  static Day? fromId(String id) {
    for (final day in values) {
      if (day.name == id) {
        return day;
      }
    }

    return null;
  }
}

enum Intensity {
  light,
  moderate,
  hard;

  String get label => '${name[0].toUpperCase()}${name.substring(1)}';

  static Intensity? fromId(String id) {
    for (final intensity in values) {
      if (intensity.name == id) {
        return intensity;
      }
    }

    return null;
  }
}

class Plan {
  const Plan({
    required this.days,
    required this.time,
    required this.intensity,
    required this.durationMin,
    required this.restDayAfter,
  });

  final List<Day> days;
  // HH:MM, 24h.
  final String time;
  final Intensity intensity;
  final int durationMin;
  final bool restDayAfter;

  @override
  bool operator ==(Object other) =>
      other is Plan &&
      other.days.join() == days.join() &&
      other.time == time &&
      other.intensity == intensity &&
      other.durationMin == durationMin &&
      other.restDayAfter == restDayAfter;

  @override
  int get hashCode =>
      Object.hash(days.join(), time, intensity, durationMin, restDayAfter);
}

class TrainingSummary {
  const TrainingSummary({
    required this.workoutsDone,
    required this.workoutsPlanned,
    required this.activeMinutes,
    required this.avgIntensity,
    required this.restDays,
    required this.hardDaysInARow,
    required this.minutesVsPreviousPct,
    this.weeklyMinutes,
  });

  final int workoutsDone;
  final int workoutsPlanned;
  final int activeMinutes;
  final Intensity avgIntensity;
  final int restDays;
  final int hardDaysInARow;
  final int minutesVsPreviousPct;
  final List<int>? weeklyMinutes;

  Map<String, Object> toJson() => {
    'workoutsDone': workoutsDone,
    'workoutsPlanned': workoutsPlanned,
    'activeMinutes': activeMinutes,
    'avgIntensity': avgIntensity.name,
    'restDays': restDays,
    'hardDaysInARow': hardDaysInARow,
    'minutesVsPreviousPct': minutesVsPreviousPct,
    'weeklyMinutes': ?weeklyMinutes,
  };
}

const trainingSummary = <Period, TrainingSummary>{
  Period.thisWeek: TrainingSummary(
    workoutsDone: 1,
    workoutsPlanned: 3,
    activeMinutes: 38,
    avgIntensity: Intensity.moderate,
    restDays: 0,
    hardDaysInARow: 1,
    minutesVsPreviousPct: -70,
  ),
  Period.lastWeek: TrainingSummary(
    workoutsDone: 3,
    workoutsPlanned: 5,
    activeMinutes: 128,
    avgIntensity: Intensity.hard,
    restDays: 1,
    hardDaysInARow: 3,
    minutesVsPreviousPct: -15,
  ),
  Period.last4Weeks: TrainingSummary(
    workoutsDone: 14,
    workoutsPlanned: 20,
    activeMinutes: 638,
    avgIntensity: Intensity.hard,
    restDays: 5,
    hardDaysInARow: 3,
    minutesVsPreviousPct: -33,
    weeklyMinutes: [190, 170, 150, 128],
  ),
};

const defaultPlan = Plan(
  days: [Day.mon, Day.tue, Day.wed, Day.fri, Day.sat],
  time: '06:30',
  intensity: Intensity.hard,
  durationMin: 45,
  restDayAfter: false,
);

const member = (name: 'Alex', goal: 'Run a 10K in 8 weeks');
