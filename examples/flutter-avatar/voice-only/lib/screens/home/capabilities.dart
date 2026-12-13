import 'package:material_ui/material_ui.dart';

class Capability {
  const Capability({
    required this.id,
    required this.title,
    required this.description,
    this.example,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final String? example;
  final IconData icon;
}

// One entry per thing the agent can do here: voice, then each client tool, then the assistant bar itself.
const capabilities = [
  Capability(
    id: 'talk',
    title: 'Talk to the agent',
    description: 'Speak naturally. The agent listens and answers by voice while you keep using the app.',
    example: '"Hi, what can you help me with?"',
    icon: Icons.mic,
  ),
  Capability(
    id: 'summary',
    title: 'Ask about your workouts',
    description: 'The agent reads your training summary for this week, last week or the last 4 weeks and answers with your numbers.',
    example: '"How did last week go?"',
    icon: Icons.manage_search,
  ),
  Capability(
    id: 'navigate',
    title: 'Navigate the app',
    description: 'Ask the agent to open Home, Workouts, Progress or Plan, and to pick the period shown on Progress.',
    example: '"Show me my progress for the last 4 weeks."',
    icon: Icons.swap_horiz,
  ),
  Capability(
    id: 'plan',
    title: 'Plan your week',
    description: 'The agent proposes a plan and opens it in a bottom sheet. Edit it, save or dismiss, and the agent reacts to what you chose.',
    example: '"Plan my next week, I want to run in the mornings."',
    icon: Icons.calendar_today_outlined,
  ),
  Capability(
    id: 'assistant',
    title: 'Pause or mute the assistant',
    description: 'The assistant bar sits above the tabs. Tap it to pause and resume the conversation, or tap the speaker to mute it. Start over from the menu in the top right corner.',
    icon: Icons.volume_up,
  ),
];
