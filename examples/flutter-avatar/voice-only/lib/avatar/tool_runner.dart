import 'package:flutter/foundation.dart';

import '../components/workout_plan_bus.dart';
import '../data/training.dart';
import '../state/app_store.dart';
import 'native_tools.dart';

String _periodError(String period) =>
    'unknown period "$period"; use ${Period.values.map((item) => item.id).join(', ')}';

// Runs the agent's client tools and answers each call through [respond].
class ToolRunner {
  ToolRunner({required this.respond, required this.tellAgent});

  // Sends { id, data } or { id, error } back to the page.
  final void Function(Map<String, Object?> result) respond;
  // Sends text to the agent as if the member typed it.
  final void Function(String text) tellAgent;

  // What the member did with the last plan sheet the agent opened; read by get_plan_result.
  PlanDecision _planDecision = const PlanOpen();
  int _latestProposal = 0;

  void run(ToolCall call) {
    debugPrint('Avatar | Tool Call - ${call.name} ${call.args}');

    final id = call.id;
    final args = call.args;

    switch (call.name) {
      case 'get_training_summary':
        final periodId = '${args['period'] ?? Period.lastWeek.id}';
        final period = Period.fromId(periodId);

        if (period == null) {
          respond({
            'id': id,
            'data': {'ok': false, 'error': _periodError(periodId)},
          });

          return;
        }

        respond({
          'id': id,
          'data': {
            'ok': true,
            'period': period.id,
            ...trainingSummary[period]!.toJson(),
          },
        });

      case 'go_to':
        final destination = '${args['destination']}';
        final tab = destinations[destination];

        if (tab == null) {
          respond({
            'id': id,
            'data': {
              'ok': false,
              'error':
                  'unknown destination "$destination"; use ${destinations.keys.join(', ')}',
            },
          });

          return;
        }

        final periodId = args['period'];

        if (tab == AppTab.progress && periodId != null) {
          final period = Period.fromId('$periodId');

          if (period == null) {
            respond({
              'id': id,
              'data': {'ok': false, 'error': _periodError('$periodId')},
            });

            return;
          }

          appStore.setProgressPeriod(period);
        }

        appStore.setTab(tab);

        respond({
          'id': id,
          'data': {
            'ok': true,
            'destination': destination,
            if (tab == AppTab.progress) 'period': appStore.progressPeriod.id,
          },
        });

      case 'propose_workout_plan':
        final parsed = parseProposedPlan(args);
        final plan = parsed.plan;

        if (plan == null) {
          respond({
            'id': id,
            'data': {'ok': false, 'error': parsed.error},
          });

          return;
        }

        // Opening a sheet settles the previous one (its onDismiss runs). Only the latest proposal may report a decision.
        final proposalId = ++_latestProposal;

        void decide(PlanDecision decision, {bool notify = true}) {
          if (proposalId != _latestProposal) {
            return;
          }

          _planDecision = decision;

          if (notify) {
            tellAgent(planDecidedEvent);
          }
        }

        _planDecision = const PlanOpen();

        WorkoutPlanBus.open(
          WorkoutPlanRequest(
            plan: plan,
            suggested: true,
            onSave: (saved, edited) => decide(PlanSaved(saved, edited: edited)),
            // Backgrounding closes the sheet but is not a member decision: record it, do not wake the agent.
            onDismiss: (reason) => decide(
              const PlanDismissed(),
              notify: reason == DismissReason.member,
            ),
          ),
        );

        // The tool does not wait for the member: answer as soon as the sheet is open so the agent can keep talking.
        respond({
          'id': id,
          'data': {'ok': true, 'opened': true},
        });

      case 'get_plan_result':
        respond({
          'id': id,
          'data': {'ok': true, ..._planDecision.toJson()},
        });

      default:
        respond({'id': id, 'error': 'Unknown native tool: ${call.name}'});
    }
  }
}
