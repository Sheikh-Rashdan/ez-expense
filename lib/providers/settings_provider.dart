import 'package:material_ui/material_ui.dart';

class SettingsProvider with ChangeNotifier {
  double? _monthlyGoal;
  bool _isDarkMode = false;

  double? get monthlyGoal => _monthlyGoal;
  bool get monthlyGoalSet => _monthlyGoal != null;
  bool get isDarkMode => _isDarkMode;

  void toggleDarkMode() {
    _isDarkMode = !isDarkMode;
    notifyListeners();
  }
}
