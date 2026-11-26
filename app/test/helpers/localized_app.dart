import 'package:flutter/material.dart';
import 'package:gawda_app/core/theme/app_theme.dart';
import 'package:gawda_app/l10n/gen/app_localizations.dart';

/// Test-only wrapper: localized Arabic RTL app with the real light theme.
Widget wrapLocalized(Widget child) => MaterialApp(
  locale: const Locale('ar'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  theme: AppTheme.light(),
  home: child,
);

/// Test-only wrapper for router-driven tests: same locale and theme, driven by
/// [config] instead of a single [home] widget.
Widget wrapLocalizedRouter(RouterConfig<Object> config) => MaterialApp.router(
  locale: const Locale('ar'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  theme: AppTheme.light(),
  routerConfig: config,
);
