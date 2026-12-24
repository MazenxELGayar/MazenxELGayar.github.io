import 'package:flutter/widgets.dart';

/// A tier the store sells, as [PortfolioStoreSupport] shows it.
@immutable
class PortfolioTierOffer {
  const PortfolioTierOffer({
    required this.name,
    required this.price,
    this.period,
    this.icon,
    this.onBuy,
    this.current = false,
  });

  /// The tier's name ("Golden Ticket").
  final String name;

  /// The price as the store formats it ("$4.99").
  final String price;

  /// How often it's paid, when it repeats ("a month"), in smaller text after
  /// the price.
  final String? period;

  /// The tier's own icon. Null: a cup, or a seat for a membership.
  final IconData? icon;

  /// Starts the purchase. Null for a tier that can't be bought now (the
  /// running plan).
  final Future<void> Function()? onBuy;

  /// The person's running plan: marked, and not bought again.
  final bool current;
}

/// Where the person stands, already in words: the app owns the rules.
@immutable
class PortfolioSupporterStanding {
  const PortfolioSupporterStanding({
    required this.note,
    this.tierName,
    this.membership,
    this.progress,
  });

  /// The tier reached ("Executive Producer"). Null before the first one.
  final String? tierName;

  /// The running membership ("Front Row member · Producer"), if any.
  final String? membership;

  /// How far the next tier is, or a thank-you once every tier is reached.
  final String note;

  /// 0 to 1 toward the next tier; null when there's none left.
  final double? progress;
}

/// The words of [PortfolioStoreSupport], in the app's own language.
@immutable
class PortfolioStoreSupportLabels {
  const PortfolioStoreSupportLabels({
    required this.signInTitle,
    required this.signInBody,
    required this.signInButton,
    required this.signInUnavailable,
    required this.signOut,
    required this.oneTime,
    required this.monthly,
    required this.oneTimeNote,
    required this.monthlyNote,
    required this.yourTier,
    required this.yourPlan,
    required this.unavailable,
    required this.retry,
  });

  final String signInTitle;
  final String signInBody;
  final String signInButton;

  /// Shown instead of [signInBody] when sign-in can't work on this device.
  final String signInUnavailable;
  final String signOut;
  final String oneTime;
  final String monthly;
  final String oneTimeNote;
  final String monthlyNote;
  final String yourTier;
  final String yourPlan;

  /// When the store gave no prices.
  final String unavailable;
  final String retry;
}
