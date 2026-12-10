import 'package:material_ui/material_ui.dart';

import '../components/screen.dart';
import '../data/training.dart';
import '../theme.dart';

const _workouts = [
  (date: 'Nov 16', type: 'Run', minutes: 38, intensity: Intensity.moderate),
  (date: 'Nov 11', type: 'Ride', minutes: 43, intensity: Intensity.hard),
  (date: 'Nov 10', type: 'Run', minutes: 40, intensity: Intensity.hard),
  (date: 'Nov 9', type: 'Strength', minutes: 45, intensity: Intensity.hard),
  (date: 'Nov 5', type: 'Run', minutes: 50, intensity: Intensity.moderate),
  (date: 'Nov 3', type: 'Yoga', minutes: 30, intensity: Intensity.light),
];

const _intensityColors = {
  Intensity.light: Color(0xFF34C759),
  Intensity.moderate: Color(0xFFFF9500),
  Intensity.hard: Color(0xFFDA2128),
};

class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Screen(
      title: 'Workouts',
      children: [
        for (final workout in _workouts)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workout.type,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${workout.date} · ${workout.minutes} min',
                        style: const TextStyle(
                          fontSize: 13,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _intensityColors[workout.intensity],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    workout.intensity.label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
