import 'package:material_ui/material_ui.dart';

import '../components/screen.dart';
import '../components/workout_plan_bus.dart';
import '../data/training.dart';
import '../state/app_store.dart';
import '../theme.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appStore,
      builder: (context, _) {
        final plan = appStore.plan;

        final details = [
          (label: 'Time', value: plan.time),
          (label: 'Intensity', value: plan.intensity.label),
          (label: 'Duration', value: '${plan.durationMin} min'),
          (label: 'Rest day after', value: plan.restDayAfter ? 'On' : 'Off'),
        ];

        return Screen(
          title: 'Plan',
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Your weekly plan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final day in Day.values)
                          _DayBadge(
                            label: day.label,
                            active: plan.days.contains(day),
                          ),
                      ],
                    ),
                  ),
                  for (final detail in details)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Color(0xFFD1D1D6), width: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            detail.label,
                            style: const TextStyle(
                              fontSize: 15,
                              color: textSecondary,
                            ),
                          ),
                          Text(
                            detail.value,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: brand,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: () => WorkoutPlanBus.open(
                WorkoutPlanRequest(plan: plan, suggested: false),
              ),
              child: const Text('Edit plan'),
            ),
          ],
        );
      },
    );
  }
}

class _DayBadge extends StatelessWidget {
  const _DayBadge({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? brand : const Color(0xFFEEEEEE),
        shape: BoxShape.circle,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: active ? Colors.white : textSecondary,
        ),
      ),
    );
  }
}
