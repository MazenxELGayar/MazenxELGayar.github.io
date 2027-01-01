import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mazenx_portfolio/mazenx_portfolio.dart';

import 'portfolio_test.dart' show offline, pumpPage, scrollTo;

const labels = PortfolioStoreSupportLabels(
  signInTitle: 'Sign in to support',
  signInBody: 'Your badges follow you.',
  signInButton: 'Sign in with Google',
  signInUnavailable: 'Not here',
  signOut: 'Sign out',
  oneTime: 'One-time',
  monthly: 'Monthly',
  oneTimeNote: 'Every tip adds up.',
  monthlyNote: 'Front Row is monthly.',
  yourTier: 'Your tier',
  yourPlan: 'Your plan',
  unavailable: 'Tips are not available',
  retry: 'Try again',
);

PortfolioStoreSupport panel({
  String? email = 'you@example.com',
  List<PortfolioTierOffer>? tips,
  List<PortfolioTierOffer>? memberships,
  VoidCallback? onRetry,
}) => PortfolioStoreSupport(
  labels: labels,
  email: email,
  standing: const PortfolioSupporterStanding(
    tierName: 'Ticket Holder',
    note: r'$1 to Golden Ticket',
    progress: 0.5,
  ),
  tips: tips,
  memberships: memberships,
  onSignIn: () async {},
  onSignOut: () {},
  onRetry: onRetry ?? () {},
);

/// Brings [text] to the middle of the screen (clear of the header), then taps it.
Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await scrollTo(tester, finder);
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

Future<void> pumpPanel(
  WidgetTester tester,
  PortfolioStoreSupport Function() build, {
  Size size = const Size(1280, 900),
}) => pumpPage(
  tester,
  size: size,
  config: offline.copyWith(
    support: PortfolioSupport.custom,
    supportStyle: PortfolioSupportStyle.fullScreen,
    supportBuilder: (_) => build(),
  ),
);

void main() {
  testWidgets('signed out shows only the sign-in card', (tester) async {
    await pumpPanel(tester, () => panel(email: null));
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('One-time'), findsNothing);
  });

  testWidgets('tiers are cards that buy, and switch to monthly', (
    tester,
  ) async {
    final bought = <String>[];
    await pumpPanel(
      tester,
      () => panel(
        tips: [
          for (final name in ['Popcorn', 'Executive Producer'])
            PortfolioTierOffer(
              name: name,
              price: r'$0.99',
              onBuy: () async => bought.add(name),
            ),
        ],
        memberships: const [
          PortfolioTierOffer(
            name: 'Producer',
            price: r'$99.99 a month',
            current: true,
          ),
        ],
      ),
    );
    expect(find.text('Ticket Holder'), findsOneWidget);
    await tapText(tester, 'Executive Producer');
    expect(bought, ['Executive Producer']);

    await tapText(tester, 'Monthly');
    await scrollTo(tester, find.text('Producer'));
    expect(find.text(r'$99.99 a month'), findsOneWidget);
    expect(find.text('Your plan'), findsOneWidget);
  });

  testWidgets('an empty answer offers to try again', (tester) async {
    var retried = 0;
    await pumpPanel(
      tester,
      () => panel(tips: const [], onRetry: () => retried++),
      size: const Size(390, 844),
    );
    await tapText(tester, 'Try again');
    expect(retried, 1);
  });

  testWidgets('a long price and its period show in full on a phone', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      () => panel(
        tips: const [],
        memberships: const [
          PortfolioTierOffer(
            name: 'Executive Producer',
            price: 'EGP 12,345.00',
            period: '/ month',
          ),
        ],
      ),
      size: const Size(390, 844),
    );
    await tapText(tester, 'Monthly');
    final price = find.textContaining('EGP 12,345.00', findRichText: true);
    await scrollTo(tester, price);
    final paragraph = tester.renderObject<RenderParagraph>(price);
    expect(paragraph.text.toPlainText(), 'EGP 12,345.00 / month');
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(tester.takeException(), isNull);
  });
}
