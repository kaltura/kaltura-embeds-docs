import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../components/screen.dart';
import '../data/training.dart';
import '../state/app_store.dart';
import '../theme.dart';

const _chartHeight = 120.0;

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appStore,
      builder: (context, _) {
        final period = appStore.progressPeriod;
        final summary = trainingSummary[period]!;
        final weeklyMinutes = summary.weeklyMinutes;

        final cards = [
          (
            label: 'Workouts done',
            value: '${summary.workoutsDone} of ${summary.workoutsPlanned}',
          ),
          (label: 'Active minutes', value: '${summary.activeMinutes}'),
          (label: 'Avg intensity', value: summary.avgIntensity.label),
          (label: 'Rest days', value: '${summary.restDays}'),
        ];

        return Screen(
          title: 'Progress',
          children: [
            _PeriodTabs(selected: period),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 12) / 2;

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final card in cards)
                      SizedBox(
                        width: width,
                        child: _StatCard(label: card.label, value: card.value),
                      ),
                  ],
                );
              },
            ),
            if (weeklyMinutes != null) _WeeklyChart(minutes: weeklyMinutes),
          ],
        );
      },
    );
  }
}

class _PeriodTabs extends StatelessWidget {
  const _PeriodTabs({required this.selected});

  final Period selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE5E5EA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final period in Period.values)
            Expanded(
              child: Material(
                color: period == selected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => appStore.setProgressPeriod(period),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      period.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: period == selected ? brand : textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: brand,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: textSecondary),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.minutes});

  final List<int> minutes;

  @override
  Widget build(BuildContext context) {
    final maxMinutes = minutes.reduce(max);

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Minutes per week',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: _chartHeight + 44,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (index, value) in minutes.indexed)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '$value',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      Container(
                        width: 32,
                        height: value / maxMinutes * _chartHeight,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: brand,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      Text(
                        'Week ${index + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
