import 'package:material_ui/material_ui.dart';

class SettingsProvider with ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  void toggleDarkMode() {
    _isDarkMode = !isDarkMode;
    notifyListeners();
  }
}
