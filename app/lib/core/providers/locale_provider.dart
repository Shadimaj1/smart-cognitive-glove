import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'shared_preferences_provider.dart';

part 'locale_provider.g.dart';

/// The selected UI locale, persisted in shared preferences.
///
/// Generated provider: `appLocaleProvider` (riverpod_generator).
@Riverpod(keepAlive: true)
class AppLocale extends _$AppLocale {
  static const String storageKey = 'selected_locale';

  @override
  Locale build() {
    final code = ref.watch(sharedPreferencesProvider).getString(storageKey);
    if (code == null || code.isEmpty) return const Locale('en');
    final parts = code.split('_');
    final locale = Locale(parts[0], parts.length > 1 ? parts[1] : null);
    return SupportedLocales.isSupported(locale) ? locale : const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final code = locale.countryCode != null
        ? '${locale.languageCode}_${locale.countryCode}'
        : locale.languageCode;
    await ref.read(sharedPreferencesProvider).setString(storageKey, code);
  }

  Future<void> setLocaleFromLanguageCode(String languageCode) =>
      setLocale(Locale(languageCode));
}

/// Supported locales.
class SupportedLocales {
  static const List<Locale> locales = [
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  static const Map<String, String> localeNames = {
    'en': 'English',
    'es': 'Español',
    'fr': 'Français',
  };

  static String getLocaleName(String languageCode) =>
      localeNames[languageCode] ?? languageCode;

  static bool isSupported(Locale locale) =>
      locales.any((l) => l.languageCode == locale.languageCode);
}
