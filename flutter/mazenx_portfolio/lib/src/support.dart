import 'package:flutter/foundation.dart';

/// How the support (tip) section shows.
///
/// App stores have rules about payments: Google Play and the App Store don't
/// allow an app to send people to outside payment (PayPal, InstaPay) for
/// something they could pay for in the app. Pick the mode per build, or let
/// [PortfolioSupport.forPlatform] pick it.
enum PortfolioSupport {
  /// No support section.
  hidden,

  /// The InstaPay and PayPal links from the site. Only for builds that ship
  /// outside Google Play and the App Store (the web, Windows, macOS, Linux,
  /// the Microsoft Store: see the README).
  links,

  /// The section with the app's own widget in place of the links
  /// ([PortfolioConfig.supportBuilder]), e.g. in-app purchase tip buttons.
  custom;

  /// The mode the store rules allow on the platform this runs on.
  ///
  /// - Android and iOS: [custom] when the app has its own store billing (it
  ///   passes [PortfolioConfig.supportBuilder]), [hidden] without. Never
  ///   [links].
  /// - Everywhere else (the web, Windows, macOS, Linux): [links].
  ///
  /// [platform] and [isWeb] default to the running platform; tests pass them.
  static PortfolioSupport forPlatform({
    required bool hasStoreBilling,
    TargetPlatform? platform,
    bool? isWeb,
  }) {
    if (isWeb ?? kIsWeb) return links;
    switch (platform ?? defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return hasStoreBilling ? custom : hidden;
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return links;
    }
  }
}

/// How the support section is laid out.
enum PortfolioSupportStyle {
  /// A section like the others: title beside the note and the tip buttons.
  section,

  /// The first screen: the whole page height, centred, with a "See my work"
  /// button (and a bouncing arrow) that scrolls on to the next section. Put
  /// the support section first for this (see the README).
  fullScreen,
}
