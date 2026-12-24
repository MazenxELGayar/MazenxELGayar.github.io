part of 'portfolio_page.dart';

// The store's tips and monthly membership, for an app that sells them through
// its store's billing. Optional: an app puts [PortfolioStoreSupport] in its
// [PortfolioConfig.supportBuilder], or keeps a widget of its own.

/// Tips and a monthly membership through the store: sign in, where the person
/// stands, then the tiers, one-time or monthly, as cards that keep their size
/// (two columns on a phone, more on a wider window).
///
/// It only draws: the app owns the store, the sign-in and the words (see
/// [PortfolioStoreSupportLabels]), and rebuilds it when they change. Lives
/// inside a [PortfolioPage] (its [PortfolioConfig.supportBuilder]), and takes
/// the page's look.
class PortfolioStoreSupport extends StatefulWidget {
  const PortfolioStoreSupport({
    super.key,
    required this.labels,
    required this.email,
    required this.standing,
    required this.tips,
    required this.memberships,
    required this.onSignIn,
    required this.onSignOut,
    required this.onRetry,
    this.signInAvailable = true,
  });

  final PortfolioStoreSupportLabels labels;

  /// The signed-in account; null shows the sign-in card.
  final String? email;
  final PortfolioSupporterStanding standing;

  /// One-time tips. Null while loading; empty when the store gave none.
  final List<PortfolioTierOffer>? tips;

  /// Monthly tiers, the same way as [tips].
  final List<PortfolioTierOffer>? memberships;
  final Future<void> Function() onSignIn;
  final VoidCallback onSignOut;

  /// Asks the store again after it gave nothing.
  final VoidCallback onRetry;
  final bool signInAvailable;

  @override
  State<PortfolioStoreSupport> createState() => _PortfolioStoreSupportState();
}

class _PortfolioStoreSupportState extends State<PortfolioStoreSupport> {
  bool _monthly = false;

  @override
  Widget build(BuildContext context) {
    final l = widget.labels;
    if (widget.email == null) {
      return _SignInCard(
        labels: l,
        available: widget.signInAvailable,
        onSignIn: widget.onSignIn,
      );
    }
    final theme = context.pt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.account_circle_rounded,
              size: context.s(18),
              color: theme.muted,
            ),
            SizedBox(width: context.s(8)),
            Expanded(
              child: Text(
                widget.email!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.style(PortfolioTextRole.caption),
              ),
            ),
            _Btn(
              label: l.signOut,
              kind: PortfolioButtonKind.text,
              iconName: 'logout',
              onPressed: widget.onSignOut,
            ),
          ],
        ),
        SizedBox(height: context.s(12)),
        _StandingCard(standing: widget.standing, labels: l),
        SizedBox(height: context.s(20)),
        _Toggle(
          options: [l.oneTime, l.monthly],
          selected: _monthly ? 1 : 0,
          onChanged: (i) => setState(() => _monthly = i == 1),
        ),
        SizedBox(height: context.s(10)),
        Text(
          _monthly ? l.monthlyNote : l.oneTimeNote,
          style: theme.style(PortfolioTextRole.caption),
        ),
        SizedBox(height: context.s(14)),
        _Offers(
          offers: _monthly ? widget.memberships : widget.tips,
          monthly: _monthly,
          labels: l,
          onRetry: widget.onRetry,
        ),
      ],
    );
  }
}

/// Asks to sign in before any purchase.
class _SignInCard extends StatelessWidget {
  const _SignInCard({
    required this.labels,
    required this.available,
    required this.onSignIn,
  });

  final PortfolioStoreSupportLabels labels;
  final bool available;
  final Future<void> Function() onSignIn;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    return _Box(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            labels.signInTitle,
            style: theme.style(PortfolioTextRole.cardTitle),
          ),
          SizedBox(height: context.s(6)),
          Text(
            available ? labels.signInBody : labels.signInUnavailable,
            style: theme.style(PortfolioTextRole.body),
          ),
          if (available) ...[
            SizedBox(height: context.s(16)),
            _Btn(
              label: labels.signInButton,
              kind: PortfolioButtonKind.filled,
              onPressed: onSignIn,
            ),
          ],
        ],
      ),
    );
  }
}

/// A card in the page's look; tinted with the accent when [highlight].
class _Box extends StatelessWidget {
  const _Box({required this.child, this.highlight = false});

  final Widget child;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    return Container(
      padding: EdgeInsets.all(context.s(16)),
      decoration: BoxDecoration(
        color: highlight
            ? theme.accent.withValues(alpha: theme.isDark ? 0.12 : 0.07)
            : theme.surface,
        borderRadius: BorderRadius.circular(theme.cardRadius),
        border: Border.all(
          color: highlight
              ? theme.accent.withValues(alpha: 0.45)
              : theme.cardBorder,
          width: theme.borderWidth,
        ),
      ),
      child: child,
    );
  }
}

/// The tier reached, the membership, and how far the next tier is.
class _StandingCard extends StatelessWidget {
  const _StandingCard({required this.standing, required this.labels});

  final PortfolioSupporterStanding standing;
  final PortfolioStoreSupportLabels labels;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final progress = standing.progress;
    final note = Text(
      standing.note,
      style: theme.style(PortfolioTextRole.caption),
    );
    final bar = progress == null
        ? null
        : ClipRRect(
            borderRadius: BorderRadius.circular(context.s(6)),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: context.s(6),
              color: theme.accent,
              backgroundColor: theme.accent.withValues(alpha: 0.15),
            ),
          );
    final tier = standing.tierName;
    final membership = standing.membership;
    if (tier == null && membership == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          note,
          if (bar != null) ...[SizedBox(height: context.s(8)), bar],
        ],
      );
    }
    return _Box(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(context.s(10)),
                decoration: BoxDecoration(
                  color: theme.buttonBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite_rounded,
                  size: context.s(20),
                  color: theme.buttonText,
                ),
              ),
              SizedBox(width: context.s(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      labels.yourTier,
                      style: theme.style(PortfolioTextRole.caption),
                    ),
                    Text(
                      tier ?? '—',
                      // Two lines: a long tier name in the display font
                      // ("Executive Producer") shows whole on a phone.
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.style(PortfolioTextRole.sectionTitle),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (membership != null) ...[
            SizedBox(height: context.s(10)),
            Row(
              children: [
                Icon(
                  Icons.event_seat_rounded,
                  size: context.s(16),
                  color: theme.accent,
                ),
                SizedBox(width: context.s(6)),
                Expanded(
                  child: Text(
                    membership,
                    style: theme.style(PortfolioTextRole.cardSubtitle),
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: context.s(12)),
          note,
          if (bar != null) ...[SizedBox(height: context.s(8)), bar],
        ],
      ),
    );
  }
}

/// A few exclusive options in one pill.
class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final radius = BorderRadius.circular(theme.buttonRadius);
    return Container(
      padding: EdgeInsets.all(context.s(4)),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: radius,
        border: Border.all(color: theme.cardBorder, width: theme.borderWidth),
      ),
      child: Row(
        children: [
          for (final (i, label) in options.indexed)
            Expanded(
              key: ValueKey('portfolio-support-option-$i'),
              child: _Pressable(
                onTap: i == selected ? null : () => onChanged(i),
                radius: radius,
                color: i == selected ? theme.buttonBackground : null,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: context.s(10)),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.style(
                      PortfolioTextRole.button,
                      color: i == selected ? theme.buttonText : theme.text,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The tiers as a grid, a spinner while loading, or a retry.
class _Offers extends StatelessWidget {
  const _Offers({
    required this.offers,
    required this.monthly,
    required this.labels,
    required this.onRetry,
  });

  final List<PortfolioTierOffer>? offers;
  final bool monthly;
  final PortfolioStoreSupportLabels labels;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final list = offers;
    if (list == null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: context.s(16)),
        child: Center(
          child: SizedBox.square(
            dimension: context.s(28),
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: theme.accent,
            ),
          ),
        ),
      );
    }
    if (list.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(labels.unavailable, style: theme.style(PortfolioTextRole.body)),
          SizedBox(height: context.s(10)),
          _Btn(label: labels.retry, iconName: 'refresh', onPressed: onRetry),
        ],
      );
    }
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: context.s(220),
        mainAxisExtent: context.s(78),
        crossAxisSpacing: context.s(10),
        mainAxisSpacing: context.s(10),
      ),
      children: [
        for (final o in list)
          _TierTile(offer: o, monthly: monthly, labels: labels),
      ],
    );
  }
}

/// One tier: its icon and name over its price, each on one line.
class _TierTile extends StatefulWidget {
  const _TierTile({
    required this.offer,
    required this.monthly,
    required this.labels,
  });

  final PortfolioTierOffer offer;
  final bool monthly;
  final PortfolioStoreSupportLabels labels;

  @override
  State<_TierTile> createState() => _TierTileState();
}

class _TierTileState extends State<_TierTile> {
  bool _busy = false;

  Future<void> _buy() async {
    final buy = widget.offer.onBuy;
    if (buy == null || _busy) return;
    setState(() => _busy = true);
    try {
      await buy();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final o = widget.offer;
    final radius = BorderRadius.circular(theme.cardRadius);
    return _Pressable(
      onTap: o.current || o.onBuy == null ? null : _buy,
      radius: radius,
      color: o.current
          ? theme.accent.withValues(alpha: theme.isDark ? 0.16 : 0.09)
          : theme.surface,
      hoverColor: theme.accent.withValues(alpha: theme.isDark ? 0.14 : 0.08),
      border: Border.all(
        color: o.current ? theme.accent : theme.cardBorder,
        width: theme.borderWidth,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.s(14),
          vertical: context.s(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  o.icon ??
                      (widget.monthly
                          ? Icons.event_seat_rounded
                          : Icons.local_cafe_rounded),
                  size: context.s(18),
                  color: theme.accent,
                ),
                SizedBox(width: context.s(8)),
                // Shrunk to fit, so a long name ("Executive Producer") is
                // whole beside its icon.
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      o.name,
                      maxLines: 1,
                      softWrap: false,
                      style: theme.style(
                        PortfolioTextRole.cardSubtitle,
                        color: theme.text,
                      ),
                    ),
                  ),
                ),
                if (_busy) ...[
                  SizedBox(width: context.s(6)),
                  SizedBox.square(
                    dimension: context.s(16),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.accent,
                    ),
                  ),
                ] else if (o.current) ...[
                  SizedBox(width: context.s(6)),
                  Icon(
                    Icons.check_circle_rounded,
                    size: context.s(16),
                    color: theme.accent,
                  ),
                ],
              ],
            ),
            Row(
              children: [
                // The whole price and its period, shrunk to fit the tile
                // when the store's price is long ("EGP 1,250.00 / month"):
                // never cut off.
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text.rich(
                      TextSpan(
                        text: o.price,
                        style: theme.style(
                          PortfolioTextRole.cardTitle,
                          color: theme.accent,
                        ),
                        children: [
                          if (o.period case final period?)
                            TextSpan(
                              text: ' $period',
                              style: theme.style(PortfolioTextRole.caption),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ),
                if (o.current) ...[
                  SizedBox(width: context.s(6)),
                  Text(
                    widget.labels.yourPlan,
                    maxLines: 1,
                    style: theme.style(
                      PortfolioTextRole.caption,
                      color: theme.accent,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
