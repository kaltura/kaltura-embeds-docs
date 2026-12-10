import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import 'capabilities.dart';

const _iconSize = 24.0;
const _duration = Duration(milliseconds: 240);
const _curve = Curves.easeOutCubic;
const _bodyStyle = TextStyle(fontSize: 15, height: 22 / 15);

class CapabilityCard extends StatelessWidget {
  const CapabilityCard({
    super.key,
    required this.capability,
    required this.open,
    required this.onTap,
  });

  final Capability capability;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final example = capability.example;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: brandTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        capability.icon,
                        size: _iconSize,
                        color: brand,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          capability.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                            color: textPrimary,
                          ),
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: open ? 0.5 : 0,
                      duration: _duration,
                      curve: _curve,
                      child: const Icon(
                        Icons.expand_more,
                        size: _iconSize,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ClipRect(
              child: AnimatedAlign(
                alignment: Alignment.topCenter,
                heightFactor: open ? 1 : 0,
                duration: _duration,
                curve: _curve,
                child: AnimatedOpacity(
                  opacity: open ? 1 : 0,
                  duration: _duration,
                  curve: _curve,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          capability.description,
                          style: _bodyStyle.copyWith(
                            color: const Color(0xFF6C6C70),
                          ),
                        ),
                        if (example != null)
                          Container(
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFC7C7CC),
                                width: 0.5,
                              ),
                            ),
                            child: Text(
                              example,
                              style: _bodyStyle.copyWith(color: textPrimary),
                            ),
                          ),
                      ],
                    ),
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
