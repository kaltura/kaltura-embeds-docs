import 'package:material_ui/material_ui.dart';

import '../theme.dart';

const _dotCount = 5;
const _dotSize = 3.0;
const _maxScale = 4.0;
const _step = Duration(milliseconds: 220);
const _stagger = Duration(milliseconds: 90);

// A row of dots that turns into a bouncing equalizer while the agent speaks.
class SpeakingIndicator extends StatefulWidget {
  const SpeakingIndicator({super.key, required this.speaking});

  final bool speaking;

  @override
  State<SpeakingIndicator> createState() => _SpeakingIndicatorState();
}

class _SpeakingIndicatorState extends State<SpeakingIndicator>
    with SingleTickerProviderStateMixin {
  // One loop: each dot rises and falls in turn, then the row rests until the last dot is down.
  static final _cycle = _stagger * (_dotCount - 1) + _step * 2;

  late final _controller = AnimationController(vsync: this, duration: _cycle);

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(SpeakingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.speaking != widget.speaking) {
      _sync();
    }
  }

  void _sync() {
    if (widget.speaking) {
      _controller.repeat();
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // 0 to 1 and back for the dot at [index], at the current point of the cycle.
  double _dotProgress(int index) {
    final elapsed = _controller.value * _cycle.inMicroseconds;
    final local =
        (elapsed - _stagger.inMicroseconds * index) / _step.inMicroseconds;

    if (local <= 0 || local >= 2) {
      return 0;
    }

    return local <= 1 ? local : 2 - local;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _dotSize * _maxScale,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _dotSize,
          children: [
            for (var index = 0; index < _dotCount; index++)
              Transform.scale(
                scaleX: 1,
                scaleY: 1 + (_maxScale - 1) * _dotProgress(index),
                child: Container(
                  width: _dotSize,
                  height: _dotSize,
                  decoration: const BoxDecoration(
                    color: brand,
                    borderRadius: BorderRadius.all(
                      Radius.circular(_dotSize / 2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
