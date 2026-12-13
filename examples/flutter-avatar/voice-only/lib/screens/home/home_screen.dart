import 'package:material_ui/material_ui.dart';

import '../../components/screen.dart';
import '../../theme.dart';
import 'capabilities.dart';
import 'capability_card.dart';
import 'kaltura_mark.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _openId = capabilities.first.id;

  @override
  Widget build(BuildContext context) {
    return Screen(
      title: 'Try Kaltura Agent',
      header: const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            KalturaMark(),
            SizedBox(width: 8),
            Text(
              'kaltura',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                letterSpacing: -1,
                color: textPrimary,
              ),
            ),
          ],
        ),
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info, size: 24, color: brand),
              SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Demo app.',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      TextSpan(
                        text: ' This app shows how to embed Kaltura Agent in a Flutter app. The workout data is sample content.',
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 15,
                    height: 22 / 15,
                    color: Color(0xFF3A3A3C),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 24, bottom: 12),
          child: Text(
            'What you can do in this MVP',
            style: TextStyle(fontSize: 15, color: textSecondary),
          ),
        ),
        for (final capability in capabilities)
          CapabilityCard(
            key: ValueKey(capability.id),
            capability: capability,
            open: capability.id == _openId,
            onTap: () => setState(
              () => _openId = _openId == capability.id ? null : capability.id,
            ),
          ),
      ],
    );
  }
}
