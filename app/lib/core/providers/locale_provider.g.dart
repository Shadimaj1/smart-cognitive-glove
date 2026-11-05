// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The selected UI locale, persisted in shared preferences.
///
/// Generated provider: `appLocaleProvider` (riverpod_generator).

@ProviderFor(AppLocale)
final appLocaleProvider = AppLocaleProvider._();

/// The selected UI locale, persisted in shared preferences.
///
/// Generated provider: `appLocaleProvider` (riverpod_generator).
final class AppLocaleProvider extends $NotifierProvider<AppLocale, Locale> {
  /// The selected UI locale, persisted in shared preferences.
  ///
  /// Generated provider: `appLocaleProvider` (riverpod_generator).
  AppLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocaleHash();

  @$internal
  @override
  AppLocale create() => AppLocale();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$appLocaleHash() => r'12fe5c50d2d8443ccd1b8777820f491247a46b39';

/// The selected UI locale, persisted in shared preferences.
///
/// Generated provider: `appLocaleProvider` (riverpod_generator).

abstract class _$AppLocale extends $Notifier<Locale> {
  Locale build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale, Locale>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale, Locale>,
              Locale,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
