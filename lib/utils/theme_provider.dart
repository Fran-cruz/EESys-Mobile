/*
 *   Webkul Software.
 *   @package Mobikul Application Code.
 *   @Category Mobikul
 *   @author Webkul <support@webkul.com>
 *   @Copyright (c) Webkul Software Private Limited (https://webkul.com)
 *   @license https://store.webkul.com/license.html
 *   @link https://store.webkul.com/license.html
 */

import 'package:bagisto_app_demo/utils/shared_preference_helper.dart';
import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  late String _isDark;
  late final SharedPreferenceHelper appStoragePref;

  String get isDark => _isDark;

  ThemeProvider() {
    _isDark = "false";
    appStoragePref = SharedPreferenceHelper();
    getPreferences();
  }

  set isDark(String value) {
    _isDark = value;
    appStoragePref.setTheme(value);
    notifyListeners();
  }

  /// Getting the theme from shared preferences and setting the theme to the theme provider.
  /// If the theme is not set in the shared preferences, Function to toggle theme between light and dark
  getPreferences() async {
    _isDark = appStoragePref.getTheme();
    notifyListeners();
    if (_isDark == "") {
      // Sin elección previa, la tienda arranca en tema claro (su marca).
      _isDark = "false";
      notifyListeners();
    } else {
      _isDark = appStoragePref.getTheme();
      notifyListeners();
    }
  }
}
