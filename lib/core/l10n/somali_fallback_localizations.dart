import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

/// Flutter iyo Material ma laha tarjumaad Af-Soomaali ah oo ku jirta
/// (`kMaterialSupportedLanguages` kuma jiro "so"). Delegates-kan waxay
/// widgets-ka nidaamka (date picker, tooltips, iwm.) u siinayaan
/// tarjumaadda Ingiriisiga marka locale-ku yahay Af-Soomaali, halka qoraalka
/// app-ka oo dhan uu ka imanayo `S` (Af-Soomaali).
const List<LocalizationsDelegate<dynamic>> somaliFallbackDelegates = [
  _FallbackDelegate<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  _FallbackDelegate<CupertinoLocalizations>(GlobalCupertinoLocalizations.delegate),
  _FallbackDelegate<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
];

class _FallbackDelegate<T> extends LocalizationsDelegate<T> {
  const _FallbackDelegate(this.inner);

  final LocalizationsDelegate<T> inner;
  static const Locale _fallback = Locale('en');

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'so';

  @override
  Future<T> load(Locale locale) => inner.load(_fallback);

  @override
  bool shouldReload(covariant LocalizationsDelegate<T> old) => false;

  @override
  Type get type => T;

  @override
  String toString() => '_FallbackDelegate<$T>(so -> en)';
}

const Locale somaliLocale = Locale('so');
