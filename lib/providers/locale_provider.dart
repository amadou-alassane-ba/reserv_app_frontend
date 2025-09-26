import 'package:flutter/material.dart';

/// Simple ChangeNotifier that holds the current app Locale.
/// Call setLocale(...) to change language and notify listeners.
class LocaleProvider extends ChangeNotifier {
  Locale? _locale;

  Locale? get locale => _locale;

  /// Set a new locale (e.g. Locale('en') or Locale('fr')).
  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }

  /// Clear the forced locale so the system locale is used again.
  void clearLocale() {
    _locale = null;
    notifyListeners();
  }
}
