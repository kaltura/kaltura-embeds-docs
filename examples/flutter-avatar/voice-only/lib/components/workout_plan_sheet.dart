import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../avatar/native_tools.dart';
import '../data/training.dart';
import '../state/app_store.dart';
import '../theme.dart';
import 'workout_plan_bus.dart';

const _sheetPadding = 20.0;
const _label = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w600,
  color: Color(0xFF56606A),
);
const _sheetText = Color(0xFF1E2227);
const _muted = Color(0xFFF3F5F7);

String _pad(int value) => value.toString().padLeft(2, '0');

// Opens the plan sheet for each request on the bus, and reports the member's decision back to the request.
// Wrap a widget that is below the app's Navigator.
class WorkoutPlanSheetHost extends StatefulWidget {
  const WorkoutPlanSheetHost({super.key, required this.child});

  final Widget child;

  @override
  State<WorkoutPlanSheetHost> createState() => _WorkoutPlanSheetHostState();
}

class _WorkoutPlanSheetHostState extends State<WorkoutPlanSheetHost>
    with WidgetsBindingObserver {
  late final void Function() _unsubscribe;
  WorkoutPlanRequest? _pending;
  Route<Plan>? _route;

  @override
  void initState() {
    super.initState();
    _unsubscribe = WorkoutPlanBus.subscribe(_open);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _unsubscribe();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _settle(reason: DismissReason.lifecycle);
    }
  }

  void _open(WorkoutPlanRequest request) {
    // A new request settles the open one first.
    _settle();

    final route = ModalBottomSheetRoute<Plan>(
      isScrollControlled: true,
      backgroundColor: Colors.white,
      modalBarrierColor: const Color(0x99000000),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _PlanForm(
        request: request,
        onSave: (plan) => Navigator.pop(context, plan),
        onDismiss: () => Navigator.pop(context),
      ),
    );

    _pending = request;
    _route = route;

    unawaited(
      Navigator.of(context).push(route).then((saved) {
        // Closed by the member: save, dismiss, swipe down or tap outside.
        if (identical(_pending, request)) {
          _route = null;
          _settle(saved: saved);
        }
      }),
    );
  }

  void _settle({Plan? saved, DismissReason reason = DismissReason.member}) {
    final current = _pending;

    if (current == null) {
      return;
    }

    _pending = null;

    final route = _route;

    _route = null;

    // Still open: the app closes it (a new request, or the app went to the background).
    if (route != null && route.isActive) {
      route.navigator?.removeRoute(route);
    }

    if (saved != null) {
      appStore.setPlan(saved);
      current.onSave?.call(saved, saved != current.plan);
    } else {
      current.onDismiss?.call(reason);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _PlanForm extends StatefulWidget {
  const _PlanForm({
    required this.request,
    required this.onSave,
    required this.onDismiss,
  });

  final WorkoutPlanRequest request;
  final ValueChanged<Plan> onSave;
  final VoidCallback onDismiss;

  @override
  State<_PlanForm> createState() => _PlanFormState();
}

class _PlanFormState extends State<_PlanForm> {
  late List<Day> _days = widget.request.plan.days;
  late int _hour = int.parse(widget.request.plan.time.split(':')[0]);
  late int _minute = int.parse(widget.request.plan.time.split(':')[1]);
  late Intensity _intensity = widget.request.plan.intensity;
  late int _durationMin = widget.request.plan.durationMin;
  late bool _restDayAfter = widget.request.plan.restDayAfter;

  void _toggleDay(Day day) => setState(() {
    _days = Day.values
        .where((item) => (item == day) != _days.contains(item))
        .toList(growable: false);
  });

  void _changeHour(int delta) =>
      setState(() => _hour = (_hour + delta + 24) % 24);

  void _changeMinute(int delta) =>
      setState(() => _minute = (_minute + delta * 5 + 60) % 60);

  void _changeDuration(int delta) => setState(
    () => _durationMin = (_durationMin + delta * durationStep).clamp(
      minDuration,
      maxDuration,
    ),
  );

  void _save() => widget.onSave(
    Plan(
      days: _days,
      time: '${_pad(_hour)}:${_pad(_minute)}',
      intensity: _intensity,
      durationMin: _durationMin,
      restDayAfter: _restDayAfter,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final canSave = _days.isNotEmpty;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          _sheetPadding,
          12,
          _sheetPadding,
          _sheetPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD0D5DA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your new plan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _sheetText,
                  ),
                ),
                if (widget.request.suggested)
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Text(
                      'Suggested by your coach',
                      style: TextStyle(fontSize: 13, color: brand),
                    ),
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                const Text('Days', style: _label),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final day in Day.values)
                      _Chip(
                        label: day.label,
                        active: _days.contains(day),
                        onTap: () => _toggleDay(day),
                      ),
                  ],
                ),
              ],
            ),
            _Row(
              label: 'Time',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  _Stepper(
                    value: _pad(_hour),
                    onDecrement: () => _changeHour(-1),
                    onIncrement: () => _changeHour(1),
                  ),
                  const Text(
                    ':',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _sheetText,
                    ),
                  ),
                  _Stepper(
                    value: _pad(_minute),
                    onDecrement: () => _changeMinute(-1),
                    onIncrement: () => _changeMinute(1),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                const Text('Intensity', style: _label),
                _Segmented(
                  selected: _intensity,
                  onChanged: (value) => setState(() => _intensity = value),
                ),
              ],
            ),
            _Row(
              label: 'Duration',
              child: _Stepper(
                value: '$_durationMin min',
                onDecrement: () => _changeDuration(-1),
                onIncrement: () => _changeDuration(1),
              ),
            ),
            _Row(
              label: 'Rest day after hard sessions',
              child: Switch.adaptive(
                value: _restDayAfter,
                activeTrackColor: brand,
                onChanged: (value) => setState(() => _restDayAfter = value),
              ),
            ),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: _SheetButton(
                    label: 'Dismiss',
                    background: _muted,
                    foreground: _sheetText,
                    onPressed: widget.onDismiss,
                  ),
                ),
                Expanded(
                  child: _SheetButton(
                    label: 'Save',
                    background: brand,
                    foreground: Colors.white,
                    onPressed: canSave ? _save : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(label, style: _label)),
        child,
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? brand : _muted,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 36,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : const Color(0xFF56606A),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepperButton(label: '−', onTap: onDecrement),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44),
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _sheetText,
            ),
          ),
        ),
        _StepperButton(label: '+', onTap: onIncrement),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: brandTint,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 20 / 18,
                color: brand,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.selected, required this.onChanged});

  final Intensity selected;
  final ValueChanged<Intensity> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _muted,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (final item in Intensity.values)
            Expanded(
              child: Material(
                color: item == selected ? brand : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onChanged(item),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      item.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: item == selected
                            ? Colors.white
                            : const Color(0xFF56606A),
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

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
