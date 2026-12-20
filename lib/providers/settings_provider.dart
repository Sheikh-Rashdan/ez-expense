import 'package:ez_expense/constants/k_storage_keys.dart';
import 'package:ez_expense/storage/shared_prefs_manager.dart';
import 'package:material_ui/material_ui.dart';

class SettingsProvider with ChangeNotifier {
  SettingsProvider({required bool isDarkMode}) {
    _isDarkMode = isDarkMode;
    _loadMonthlyGoal();
  }

  // dark mode
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    SharedPrefsManager.setBool(KStorageKeys.isDarkModeKey, _isDarkMode);

    notifyListeners();
  }

  // monthly goal
  int? _monthlyGoal;

  int? get monthlyGoal => _monthlyGoal;
  bool get monthlyGoalSet => _monthlyGoal != null;

  void _loadMonthlyGoal() async {
    final int retrievedMonthlyGoal = await SharedPrefsManager.getInt(
      KStorageKeys.monthlyGoalKey,
    );
    _monthlyGoal = retrievedMonthlyGoal != 0 ? retrievedMonthlyGoal : null;

    notifyListeners();
  }

  void setMonthlyGoal(int? monthlyGoal) {
    _monthlyGoal = monthlyGoal;
    SharedPrefsManager.setInt(KStorageKeys.monthlyGoalKey, _monthlyGoal ?? 0);
    notifyListeners();
  }
}
