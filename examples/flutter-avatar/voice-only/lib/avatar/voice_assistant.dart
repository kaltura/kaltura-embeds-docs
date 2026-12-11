import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../config.dart';
import '../theme.dart';
import 'avatar_session.dart';
import 'speaking_indicator.dart';

const _barPadding = 6.0;
const _fadeHeight = 24.0;
const _cardHeight = 50.0;
const _cardPadding = 16.0;
const _iconSize = 22.0;
// Just big enough for the page to play audio. The card covers it.
const _webViewSize = 16.0;

String _subtitle(
  SessionStatus status, {
  required bool agentSpeaking,
  required bool muted,
}) => switch (status) {
  SessionStatus.connecting => 'Connecting',
  SessionStatus.paused => 'Tap to talk',
  SessionStatus.connected when muted => 'Muted',
  SessionStatus.connected => agentSpeaking ? 'Speaking' : 'Listening',
  SessionStatus.disconnected => 'Call ended · tap to reconnect',
};

const _hints = <SessionStatus, String?>{
  SessionStatus.connecting: null,
  SessionStatus.connected: 'Pauses the assistant',
  SessionStatus.paused: 'Resumes the assistant',
  SessionStatus.disconnected: 'Connects to the assistant again',
};

// The voice-only assistant: a native bar above the tab bar on a soft dimmed fade, with a tiny WebView under it that
// runs the session. The session connects as soon as the bar mounts. Tapping the bar pauses and resumes it.
class VoiceAssistant extends StatefulWidget {
  const VoiceAssistant({super.key});

  @override
  State<VoiceAssistant> createState() => _VoiceAssistantState();
}

class _VoiceAssistantState extends State<VoiceAssistant> {
  // Without IDs there is nothing to connect to: the bar says so instead.
  final _session = isConfigured ? AvatarSession() : null;

  @override
  void dispose() {
    _session?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // A soft dark fade behind the card, starting a little above the bar, so the card never blends into the
        // content. It lets touches through.
        const Positioned(
          top: -_fadeHeight,
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.45, 1],
                  colors: [
                    Color(0x00000000),
                    Color(0x1F000000),
                    Color(0x33000000),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: _barPadding,
            horizontal: _barPadding * 2,
          ),
          child: session == null
              ? const _Card(subtitle: 'Set PARTNER_ID and WIDGET_ID in .env')
              : ListenableBuilder(
                  listenable: session,
                  builder: (context, _) => _SessionCard(session: session),
                ),
        ),
      ],
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session});

  final AvatarSession session;

  @override
  Widget build(BuildContext context) {
    final status = session.status;
    final muted = session.muted;
    final controller = session.controller;

    return Stack(
      children: [
        // Only while a page is mounted: there is none in the background.
        if (controller != null)
          Positioned(
            top: (_cardHeight - _webViewSize) / 2,
            left: _cardPadding,
            width: _webViewSize,
            height: _webViewSize,
            child: WebViewWidget(
              key: ObjectKey(controller),
              controller: controller,
            ),
          ),
        _Card(
          subtitle: _subtitle(
            status,
            agentSpeaking: session.agentSpeaking,
            muted: muted,
          ),
          hint: _hints[status],
          speaking:
              status == SessionStatus.connected &&
              !muted &&
              session.agentSpeaking,
          onTap: session.togglePaused,
          trailing: IconButton(
            tooltip: muted ? 'Unmute assistant' : 'Mute assistant',
            icon: Icon(muted ? Icons.volume_off : Icons.volume_up),
            iconSize: _iconSize,
            color: textPrimary,
            visualDensity: VisualDensity.compact,
            // No action yet. It still takes the tap, so tapping it does not pause the bar.
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.subtitle,
    this.hint,
    this.speaking = false,
    this.onTap,
    this.trailing,
  });

  final String subtitle;
  final String? hint;
  final bool speaking;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      hint: hint,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE5E5EA)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: _cardHeight,
            child: Padding(
              padding: const EdgeInsets.only(left: _cardPadding, right: 4),
              child: Row(
                children: [
                  SpeakingIndicator(speaking: speaking),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'AI assistant',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
