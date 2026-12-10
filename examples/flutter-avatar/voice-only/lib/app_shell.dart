import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'avatar/voice_assistant.dart';
import 'components/more_menu.dart';
import 'components/voice_coach_promo.dart';
import 'components/workout_plan_sheet.dart';
import 'screens/home/home_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/workouts_screen.dart';
import 'state/app_store.dart';
import 'theme.dart';
import 'utils/storage.dart';

// Let the member see the home screen for a moment before the promo appears.
const _promoDelay = Duration(milliseconds: 1500);

const _tabIcons = {
  AppTab.home: Icons.home,
  AppTab.workouts: Icons.fitness_center,
  AppTab.progress: Icons.bar_chart,
  AppTab.plan: Icons.calendar_today_outlined,
};

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _assistantVisible = false;
  // A new key remounts the assistant, which starts a new session.
  int _assistantSessionKey = 0;
  late final Timer _promoTimer;

  @override
  void initState() {
    super.initState();
    _promoTimer = Timer(_promoDelay, _showPromo);
  }

  @override
  void dispose() {
    _promoTimer.cancel();
    super.dispose();
  }

  Future<void> _showPromo() async {
    if (await showVoiceCoachPromo(context)) {
      _showAssistant();
    }
  }

  void _showAssistant() => setState(() => _assistantVisible = true);

  // Forget the conversation and remount the assistant, so it connects on a new thread.
  Future<void> _startNewSession() async {
    await ThreadStorage.clear();

    setState(() {
      _assistantSessionKey++;
      _assistantVisible = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WorkoutPlanSheetHost(
      child: ListenableBuilder(
        listenable: appStore,
        builder: (context, _) => Scaffold(
          backgroundColor: screenBackground,
          body: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: IndexedStack(
                  index: appStore.tab.index,
                  children: const [
                    HomeScreen(),
                    WorkoutsScreen(),
                    ProgressScreen(),
                    PlanScreen(),
                  ],
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6, right: 12),
                    child: MoreMenu(
                      items: [
                        MoreMenuItem(
                          label: 'Show avatar',
                          disabled: _assistantVisible,
                          onPressed: _showAssistant,
                        ),
                        MoreMenuItem(
                          label: 'New avatar session',
                          onPressed: _startNewSession,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // The assistant bar sits right above the tabs, so it never covers them or the screen.
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_assistantVisible)
                VoiceAssistant(key: ValueKey(_assistantSessionKey)),
              BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.white,
                selectedItemColor: brand,
                unselectedItemColor: textSecondary,
                selectedFontSize: 12,
                currentIndex: appStore.tab.index,
                onTap: (index) => appStore.setTab(AppTab.values[index]),
                items: [
                  for (final tab in AppTab.values)
                    BottomNavigationBarItem(
                      icon: Icon(_tabIcons[tab]),
                      label: tab.label,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
