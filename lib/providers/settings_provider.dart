import 'package:material_ui/material_ui.dart';

class SettingsProvider with ChangeNotifier {
  int? _monthlyGoal;
  bool _isDarkMode = false;

  int? get monthlyGoal => _monthlyGoal;
  bool get monthlyGoalSet => _monthlyGoal != null;
  bool get isDarkMode => _isDarkMode;

  void toggleDarkMode() {
    _isDarkMode = !isDarkMode;
    notifyListeners();
  }

  void setMonthlyGoal(int monthlyGoal) {
    _monthlyGoal = monthlyGoal;
    notifyListeners();
  }
}
