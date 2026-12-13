import 'package:material_ui/material_ui.dart';

import '../theme.dart';

const _benefits = [
  'Ask about your workouts, hands-free',
  'A weekly plan built around you',
  'Check-ins that keep you on track',
];

const _bodyStyle = TextStyle(
  fontSize: 15,
  height: 21 / 15,
  color: Color(0xFF3A3A3C),
);

// Shows the promo. Completes with true when the member wants to try the voice coach.
Future<bool> showVoiceCoachPromo(BuildContext context) async {
  final accepted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0x59000000),
    builder: (context) => const _VoiceCoachPromo(),
  );

  return accepted ?? false;
}

class _VoiceCoachPromo extends StatelessWidget {
  const _VoiceCoachPromo();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 140,
            color: brand,
            alignment: Alignment.center,
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: brandTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic, size: 40, color: brand),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Your coach, always on.',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Talk to a personal voice coach that knows your training, without typing a word.',
                  style: _bodyStyle,
                ),
                const SizedBox(height: 12),
                for (final benefit in _benefits)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          width: 18,
                          child: Text('•', style: _bodyStyle),
                        ),
                        Expanded(child: Text(benefit, style: _bodyStyle)),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                const Text.rich(
                  TextSpan(
                    text: 'Plans starting at just ',
                    style: _bodyStyle,
                    children: [
                      TextSpan(
                        text: r'$9 a month',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: brand,
                    minimumSize: const Size.fromHeight(44),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('See how it works'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: brand,
                    side: const BorderSide(color: brand),
                    minimumSize: const Size.fromHeight(44),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Not now'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
