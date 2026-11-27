import 'package:flutter/material.dart';
import 'package:zogo_realtor/core/storage/secure_storage_service.dart';

/// Supported language metadata for UI selectors.
class AppLanguageOption {
  final String code;
  final String nativeLabel;

  const AppLanguageOption({
    required this.code,
    required this.nativeLabel,
  });
}

/// Manages the active application locale and persists user selection.
class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController instance = LocaleController._();

  static const List<AppLanguageOption> supportedOptions = [
    AppLanguageOption(code: 'en', nativeLabel: 'English'),
    AppLanguageOption(code: 'si', nativeLabel: 'සිංහල'),
    AppLanguageOption(code: 'ta', nativeLabel: 'தமிழ்'),
  ];

  static const Set<String> _supportedCodes = {'en', 'si', 'ta'};

  final SecureStorageService _storage = SecureStorageService();

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  String get currentCode => _locale.languageCode;

  /// Loads the previously saved locale from storage, defaulting to English.
  Future<void> loadSavedLocale() async {
    final savedCode = await _storage.getLocaleCode();
    if (savedCode != null && _supportedCodes.contains(savedCode)) {
      _locale = Locale(savedCode);
    }
  }

  /// Updates the active locale immediately and persists it to storage.
  Future<void> setLocale(Locale newLocale) async {
    if (!_supportedCodes.contains(newLocale.languageCode)) return;
    if (_locale.languageCode == newLocale.languageCode) return;

    _locale = newLocale;
    notifyListeners();
    await _storage.saveLocaleCode(newLocale.languageCode);
  }
}
