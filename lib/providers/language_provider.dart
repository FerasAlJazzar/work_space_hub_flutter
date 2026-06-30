import 'package:flutter/material.dart';
import '../storage_local/shared_preferences_controller.dart';

class LanguageProvider extends ChangeNotifier {
  String? _currentLocale;

  LanguageProvider() {
    _currentLocale = SharedPrefController().languageCode;
  }

  Locale get locale {
    if (_currentLocale == null) {
      return const Locale('en');
    }
    return Locale(_currentLocale!);
  }

  bool get isArabic => locale.languageCode == 'ar';

  void setLanguage(String langCode) {
    if (_currentLocale == langCode) return;

    _currentLocale = langCode;
    SharedPrefController().setLanguage(langCode);
    notifyListeners();
  }
}
