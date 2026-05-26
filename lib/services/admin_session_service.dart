import 'package:shared_preferences/shared_preferences.dart';

class AdminSessionService {
  AdminSessionService._();

  static final AdminSessionService instance = AdminSessionService._();

  static const _adminLoggedInKey = 'admin_desktop_logged_in';

  SharedPreferences? _preferences;

  Future<bool> isAdminLoggedIn() async {
    final preferences = await _getPreferences();
    return preferences.getBool(_adminLoggedInKey) ?? false;
  }

  Future<void> setAdminLoggedIn(bool value) async {
    final preferences = await _getPreferences();
    await preferences.setBool(_adminLoggedInKey, value);
  }

  Future<void> clearAdminSession() async {
    final preferences = await _getPreferences();
    await preferences.remove(_adminLoggedInKey);
  }

  Future<SharedPreferences> _getPreferences() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }
}
