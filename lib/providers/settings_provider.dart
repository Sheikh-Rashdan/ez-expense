import 'package:ez_expense/constants/k_storage_keys.dart';
import 'package:ez_expense/database/shared_prefs_manager.dart';
import 'package:material_ui/material_ui.dart';

class SettingsProvider with ChangeNotifier {
  int? _monthlyGoal;
  bool _isDarkMode = false;

  int? get monthlyGoal => _monthlyGoal;
  bool get monthlyGoalSet => _monthlyGoal != null;
  bool get isDarkMode => _isDarkMode;

  SettingsProvider({required bool isDarkMode}) {
    _isDarkMode = isDarkMode;
    _loadMonthlyGoal();
  }

  void _loadMonthlyGoal() async {
    final int retrievedMonthlyGoal = await SharedPrefsManager.getInt(
      KStorageKeys.monthlyGoalKey,
    );
    _monthlyGoal = retrievedMonthlyGoal != 0 ? retrievedMonthlyGoal : null;
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    SharedPrefsManager.setBool(KStorageKeys.isDarkModeKey, _isDarkMode);
    notifyListeners();
  }

  void setMonthlyGoal(int monthlyGoal) {
    _monthlyGoal = monthlyGoal;
    SharedPrefsManager.setInt(KStorageKeys.monthlyGoalKey, _monthlyGoal ?? 0);
    notifyListeners();
  }
}
