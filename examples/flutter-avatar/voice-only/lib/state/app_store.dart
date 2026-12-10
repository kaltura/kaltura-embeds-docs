import 'package:flutter/foundation.dart';

import '../data/training.dart';

// The app's tabs. The label is the screen name the agent sees in the currentScreen dynamic variable.
enum AppTab {
  home('Home'),
  workouts('Workouts'),
  progress('Progress'),
  plan('Plan');

  const AppTab(this.label);

  final String label;
}

class AppStore extends ChangeNotifier {
  AppTab _tab = AppTab.home;
  Period _progressPeriod = Period.lastWeek;
  Plan _plan = defaultPlan;

  AppTab get tab => _tab;
  Period get progressPeriod => _progressPeriod;
  Plan get plan => _plan;

  void setTab(AppTab tab) {
    if (tab == _tab) {
      return;
    }

    _tab = tab;
    notifyListeners();
  }

  void setProgressPeriod(Period period) {
    if (period == _progressPeriod) {
      return;
    }

    _progressPeriod = period;
    notifyListeners();
  }

  void setPlan(Plan plan) {
    _plan = plan;
    notifyListeners();
  }
}

final appStore = AppStore();
