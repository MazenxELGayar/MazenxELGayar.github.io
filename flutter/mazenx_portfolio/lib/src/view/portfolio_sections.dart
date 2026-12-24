part of 'portfolio_page.dart';

// Every section of the site, in its order. Each reads its content from
// _Scope.data, so the live portfolio.json changes the page without an update.

// ── Hero ──────────────────────────────────────────────────────────────────

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final wide = scope.wide;
    // "Mazen EL-Gayar\n<em>Software that ships.</em>": the name, then the
    // accent tagline.
    final title = scope.tr(data.heroTitle).split('\n');
    if (!wide) return const _PhoneHero();
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _OpenToWork(data.openToWork),
        SizedBox(height: context.s(16)),
        Text(
          context.tr(data.heroEyebrow),
          style: theme.style(PortfolioTextRole.eyebrow),
        ),
        SizedBox(height: context.s(14)),
        Text(
          _plain(title.first),
          style: theme.style(PortfolioTextRole.heroName),
        ),
        if (title.length > 1)
          Text(
            _plain(title.skip(1).join(' ')),
            style: theme.style(PortfolioTextRole.heroTagline),
          ),
        SizedBox(height: context.s(18)),
        Text(
          context.tr(data.heroLede),
          style: theme
              .style(PortfolioTextRole.body)
              .copyWith(
                fontSize:
                    (theme.style(PortfolioTextRole.body).fontSize ?? 14) * 1.12,
              ),
        ),
        SizedBox(height: context.s(22)),
        _Buttons([
          for (final (i, a) in data.heroActions.indexed)
            if (a.url.startsWith('mailto:') || a.url.startsWith('tel:'))
              _Btn(
                label: _ltr(context.tr(a.text)),
                kind: PortfolioButtonKind.text,
                iconName: a.icon,
                onPressed: () => scope.open(a.url),
              )
            else
              _Btn.link(
                context,
                a,
                kind: i == 0
                    ? PortfolioButtonKind.filled
                    : PortfolioButtonKind.outlined,
              ),
        ]),
        SizedBox(height: context.s(20)),
        Wrap(
          spacing: context.s(16),
          runSpacing: context.s(8),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.tr(data.heroMeta),
              style: theme.style(PortfolioTextRole.date),
            ),
            for (final l in data.heroLinks)
              _Btn.link(context, l, kind: PortfolioButtonKind.text),
          ],
        ),
      ],
    );
    final art = _HeroArt(size: wide ? theme.avatarSize * 2.2 : null);
    return _Contained(
      vertical: context.s(wide ? 48 : 24),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 11, child: copy),
                SizedBox(width: context.s(36)),
                Expanded(flex: 9, child: art),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                copy,
                SizedBox(height: context.s(28)),
                art,
              ],
            ),
    );
  }
}

/// The hero on a phone: everything centred under the photo in its accent
/// ring, the actions and links as pills, and the intro as chips.
class _PhoneHero extends StatelessWidget {
  const _PhoneHero();

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final title = scope.tr(data.heroTitle).split('\n');
    final photo = context.s(150);
    Widget centred(Widget child) => Align(child: child);
    // The main actions full width, the email and phone in one card, then the
    // links two by two, all on the same edges.
    Widget wide(Widget child) => SizedBox(width: double.infinity, child: child);
    bool reaches(PortfolioLink a) =>
        a.url.startsWith('mailto:') || a.url.startsWith('tel:');
    final gap = context.s(10);
    final contacts = data.heroActions.where(reaches).toList();
    final links = [
      for (final l in data.heroLinks)
        wide(_Btn.link(context, l, kind: PortfolioButtonKind.outlined)),
    ];
    final actions = <Widget>[
      for (final (i, a) in data.heroActions.where((a) => !reaches(a)).indexed)
        wide(
          _Btn(
            label: _ltr(context.tr(a.text)),
            kind: i == 0
                ? PortfolioButtonKind.filled
                : PortfolioButtonKind.outlined,
            iconName: a.icon,
            onPressed: () => scope.open(a.url),
          ),
        ),
      if (contacts.isNotEmpty) _ContactRows(contacts),
      for (var i = 0; i < links.length; i += 2)
        i + 1 == links.length
            ? links[i]
            : Row(
                children: [
                  Expanded(child: links[i]),
                  SizedBox(width: gap),
                  Expanded(child: links[i + 1]),
                ],
              ),
    ];
    return _Contained(
      vertical: context.s(28),
      child: Column(
        children: [
          centred(
            Container(
              width: photo,
              height: photo,
              padding: EdgeInsets.all(context.s(4)),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: theme.accent, width: context.s(2.5)),
                boxShadow: [
                  BoxShadow(
                    color: theme.accent.withValues(
                      alpha: theme.isDark ? 0.35 : 0.18,
                    ),
                    blurRadius: context.s(28),
                  ),
                ],
              ),
              child: ClipOval(child: _Picture(data.photo)),
            ),
          ),
          SizedBox(height: context.s(20)),
          centred(_OpenToWork(data.openToWork)),
          SizedBox(height: context.s(14)),
          Text(
            context.tr(data.heroEyebrow),
            textAlign: TextAlign.center,
            style: theme.style(PortfolioTextRole.eyebrow, color: theme.accent),
          ),
          SizedBox(height: context.s(10)),
          Text(
            _plain(title.first),
            textAlign: TextAlign.center,
            style: theme.style(PortfolioTextRole.heroName),
          ),
          if (title.length > 1)
            Text(
              _plain(title.skip(1).join(' ')),
              textAlign: TextAlign.center,
              style: theme
                  .style(PortfolioTextRole.heroTagline)
                  .copyWith(
                    fontSize:
                        (theme.style(PortfolioTextRole.heroTagline).fontSize ??
                            40) *
                        0.62,
                  ),
            ),
          SizedBox(height: context.s(16)),
          Text(
            context.tr(data.heroLede),
            textAlign: TextAlign.center,
            style: theme.style(PortfolioTextRole.body, color: theme.text),
          ),
          SizedBox(height: context.s(12)),
          Text(
            context.tr(data.heroMeta),
            textAlign: TextAlign.center,
            style: theme.style(PortfolioTextRole.date),
          ),
          SizedBox(height: context.s(20)),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.s(420)),
            child: Column(
              children: [
                for (final (i, action) in actions.indexed) ...[
                  if (i > 0) SizedBox(height: gap),
                  action,
                ],
              ],
            ),
          ),
          if (data.intro.isNotEmpty) ...[
            SizedBox(height: context.s(22)),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: context.s(8),
              runSpacing: context.s(8),
              children: [for (final t in data.intro) _Chip(context.tr(t))],
            ),
          ],
        ],
      ),
    );
  }
}

/// The email and phone, a row each in one card.
class _ContactRows extends StatelessWidget {
  const _ContactRows(this.links);

  final List<PortfolioLink> links;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final theme = scope.theme;
    return _Card(
      padding: EdgeInsets.symmetric(vertical: context.s(4)),
      child: Column(
        children: [
          for (final (i, link) in links.indexed) ...[
            if (i > 0) Divider(height: 1, color: theme.cardBorder),
            _Pressable(
              onTap: () => scope.open(link.url),
              radius: BorderRadius.circular(theme.cardRadius),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.s(16),
                  vertical: context.s(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      theme.icon(link.icon),
                      size: context.s(18),
                      color: theme.accent,
                    ),
                    SizedBox(width: context.s(12)),
                    Expanded(
                      child: Text(
                        _ltr(context.tr(link.text)),
                        style: theme.style(
                          PortfolioTextRole.button,
                          color: theme.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The photo in its orbits, with the skill tags and the caption, on a card
/// with the accent glow.
class _HeroArt extends StatelessWidget {
  const _HeroArt({this.size});

  final double? size;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final theme = scope.theme;
    final data = scope.data;
    final tags = data.orbitTags;
    const spots = [
      AlignmentDirectional(-0.78, -0.62),
      AlignmentDirectional(0.92, -0.2),
      AlignmentDirectional(-0.62, 0.66),
      AlignmentDirectional(0.7, 0.72),
    ];
    return AspectRatio(
      aspectRatio: 1.2,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(theme.cardRadius * 1.4),
          border: Border.all(color: theme.cardBorder, width: theme.borderWidth),
          gradient: RadialGradient(
            radius: 0.75,
            colors: [
              theme.accentGradient.first.withValues(
                alpha: theme.isDark ? 0.85 : 0.14,
              ),
              theme.accentGradient.last.withValues(
                alpha: theme.isDark ? 0.25 : 0.04,
              ),
              theme.surface.withValues(alpha: 0),
            ],
            stops: const [0, 0.45, 1],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final photo = box.maxHeight * 0.42;
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _OrbitPainter(
                      color: theme.text.withValues(
                        alpha: theme.isDark ? 0.22 : 0.16,
                      ),
                    ),
                  ),
                ),
                Align(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: photo,
                        height: photo,
                        padding: EdgeInsets.all(context.s(5)),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.isDark
                              ? theme.background
                              : theme.surface,
                          boxShadow: theme.cardShadow,
                        ),
                        child: ClipOval(child: _Picture(data.photo)),
                      ),
                      if (data.orbitCaption != null) ...[
                        SizedBox(height: context.s(10)),
                        Text(
                          context.tr(data.orbitCaption),
                          style: theme.style(
                            PortfolioTextRole.footer,
                            color: theme.text,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                for (final (i, tag) in tags.take(spots.length).indexed)
                  Align(
                    alignment: spots[i],
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.s(12),
                        vertical: context.s(8),
                      ),
                      decoration: BoxDecoration(
                        color: theme.surface,
                        borderRadius: BorderRadius.circular(context.s(8)),
                        border: Border.all(
                          color: theme.cardBorder,
                          width: theme.borderWidth,
                        ),
                        boxShadow: theme.cardShadow,
                      ),
                      child: Text(
                        '${context.tr(tag)}  ${_arrow(context)}',
                        style: theme.style(
                          PortfolioTextRole.chip,
                          color: theme.text,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    final c = size.center(Offset.zero);
    for (final (w, h, angle) in [(0.78, 0.5, -0.35), (0.62, 0.72, 0.5)]) {
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * w,
          height: size.height * h,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.color != color;
}

/// "PRODUCT ENGINEERING · MOBILE · WEB · … · END-TO-END DELIVERY".
class _IntroStrip extends StatelessWidget {
  const _IntroStrip();

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final theme = scope.theme;
    final band = theme.isDark ? theme.surface : theme.text;
    final ink = theme.isDark ? theme.secondaryText : theme.background;
    final style = theme.style(PortfolioTextRole.footer, color: ink);
    final items = [for (final s in scope.data.intro) context.tr(s)];
    // On a phone the hero shows these as chips.
    if (!scope.wide) return const SizedBox.shrink();
    return ColoredBox(
      color: band,
      child: _Contained(
        vertical: context.s(16),
        child: scope.wide
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final t in items) Flexible(child: Text(t, style: style)),
                ],
              )
            : Wrap(
                spacing: context.s(18),
                runSpacing: context.s(8),
                children: [for (final t in items) Text(t, style: style)],
              ),
      ),
    );
  }
}

// ── Selected work and studio games ────────────────────────────────────────

class _Work extends StatelessWidget {
  const _Work({required this.projects});

  final List<PortfolioProject> projects;

  @override
  Widget build(BuildContext context) => _Contained(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle('work', context.scope.data.workHeading),
        _Grid(children: [for (final p in projects) _ProjectCard(project: p)]),
      ],
    ),
  );
}

/// A project or game, as on the site: picture with its label, topline, title,
/// summary, numbers, "See more" for the full story, tags, app tiles, links,
/// and "My contribution".
class _ProjectCard extends StatefulWidget {
  const _ProjectCard({required this.project});

  final PortfolioProject project;

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _more = false;
  bool _contribution = false;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final theme = scope.theme;
    final p = widget.project;
    final side = p.side.map(context.tr).where((s) => s.isNotEmpty).join(' · ');
    final card = _Card(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProjectVisual(project: p),
          Padding(
            padding: theme.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        context.tr(p.topline),
                        style: theme.style(PortfolioTextRole.cardSubtitle),
                      ),
                    ),
                    if (side.isNotEmpty) ...[
                      SizedBox(width: context.s(12)),
                      Flexible(
                        child: Text(
                          side.toUpperCase(),
                          textAlign: TextAlign.end,
                          style: theme.style(PortfolioTextRole.cardSubtitle),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: context.s(10)),
                Text(
                  context.tr(p.title),
                  style: theme.style(PortfolioTextRole.cardTitle),
                ),
                if (p.summary != null) ...[
                  SizedBox(height: context.s(8)),
                  Text(
                    context.tr(p.summary),
                    style: theme.style(PortfolioTextRole.body),
                  ),
                ],
                if (p.facts.isNotEmpty) ...[
                  SizedBox(height: context.s(14)),
                  Wrap(
                    spacing: context.s(16),
                    runSpacing: context.s(6),
                    children: [for (final f in p.facts) _Fact(f)],
                  ),
                ],
                if (p.long != null) ...[
                  _Expand(
                    open: _more,
                    child: Padding(
                      padding: EdgeInsets.only(top: context.s(12)),
                      child: Text(
                        context.tr(p.long),
                        style: theme.style(PortfolioTextRole.body),
                      ),
                    ),
                  ),
                  SizedBox(height: context.s(14)),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _Btn(
                      label: scope.tr(
                        PortfolioString.key(
                          _more ? 'dialog_close' : 'see_more',
                        ),
                      ),
                      kind: _more
                          ? PortfolioButtonKind.outlined
                          : PortfolioButtonKind.filled,
                      iconName: _more ? 'collapse' : 'expand',
                      onPressed: () => setState(() => _more = !_more),
                    ),
                  ),
                ],
                if (p.tags.isNotEmpty) ...[
                  SizedBox(height: context.s(14)),
                  Wrap(
                    spacing: context.s(6),
                    runSpacing: context.s(6),
                    textDirection: TextDirection.ltr,
                    children: [for (final t in p.tags) _Chip(t)],
                  ),
                ],
                if (p.apps.isNotEmpty) ...[
                  SizedBox(height: context.s(14)),
                  Wrap(
                    spacing: context.s(8),
                    runSpacing: context.s(8),
                    children: [for (final a in p.apps) _AppTile(app: a)],
                  ),
                ],
                if (p.links.isNotEmpty) ...[
                  SizedBox(height: context.s(14)),
                  _Buttons([for (final l in p.links) _Btn.link(context, l)]),
                ],
                if (p.contribution != null) ...[
                  SizedBox(height: context.s(12)),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _Btn(
                      label: scope.tr(
                        const PortfolioString.key('my_contribution'),
                      ),
                      iconName: _contribution ? 'collapse' : 'expand',
                      onPressed: () =>
                          setState(() => _contribution = !_contribution),
                    ),
                  ),
                  _Expand(
                    open: _contribution,
                    child: Padding(
                      padding: EdgeInsets.only(top: context.s(12)),
                      child: Text(
                        context.tr(p.contribution),
                        style: theme.style(PortfolioTextRole.body),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    final builder = theme.projectCardBuilder;
    final shown = builder == null ? card : builder(context, p, card);
    // `#project-<id>` links (pub.dev in the hero) scroll here.
    return KeyedSubtree(key: scope.anchor('project-${p.id}'), child: shown);
  }
}

/// The project's picture: a game cover edge to edge, or a logo whole on the
/// MyFlix backdrop (neutral, with a soft accent glow).
class _ProjectVisual extends StatelessWidget {
  const _ProjectVisual({required this.project});

  final PortfolioProject project;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final p = project;
    final label = p.label == null ? null : context.tr(p.label);
    final backdrop = BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: theme.isDark
            ? [
                Color.lerp(theme.surface, theme.text, 0.02)!,
                Color.lerp(theme.surface, theme.background, 0.6)!,
              ]
            : [
                theme.surface,
                Color.lerp(theme.surface, theme.background, 0.9)!,
              ],
      ),
    );
    final glow = BoxDecoration(
      gradient: RadialGradient(
        center: const Alignment(0, 1.25),
        radius: 0.9,
        colors: [
          theme.accent.withValues(alpha: theme.isDark ? 0.28 : 0.12),
          theme.accent.withValues(alpha: 0),
        ],
      ),
    );
    final picture = AspectRatio(
      aspectRatio: p.cover ? 16 / 9 : 2.4,
      child: p.cover
          ? _Picture(p.image)
          : Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.s(40),
                vertical: context.s(20),
              ),
              child: _Picture(p.image, fit: BoxFit.contain),
            ),
    );
    // The label has its own strip: over the picture it covered the logo.
    return DecoratedBox(
      decoration: backdrop,
      child: DecoratedBox(
        decoration: glow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.s(18),
                  vertical: context.s(12),
                ),
                child: Text(
                  label,
                  style: theme.style(PortfolioTextRole.cardSubtitle),
                ),
              ),
            picture,
          ],
        ),
      ),
    );
  }
}

/// One app of a project (DoctorVoice for Doctors, LeanGo FM…).
class _AppTile extends StatelessWidget {
  const _AppTile({required this.app});

  final PortfolioApp app;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final caption = app.caption;
    return Tooltip(
      message: app.name,
      child: Semantics(
        label: app.name,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _LogoTile(
              app.image,
              size: context.s(64),
              fills: app.fills,
              fallback: app.name,
            ),
            if (caption != null)
              PositionedDirectional(
                bottom: context.s(4),
                end: context.s(4),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.s(5),
                    vertical: context.s(1),
                  ),
                  decoration: BoxDecoration(
                    color: theme.buttonBackground,
                    borderRadius: BorderRadius.circular(context.s(4)),
                  ),
                  child: Text(
                    context.tr(caption),
                    style: theme
                        .style(
                          PortfolioTextRole.caption,
                          color: theme.buttonText,
                        )
                        .copyWith(
                          fontSize: context.pt.fontSize(9),
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Experience ────────────────────────────────────────────────────────────

class _Experience extends StatelessWidget {
  const _Experience();

  @override
  Widget build(BuildContext context) {
    final data = context.scope.data;
    final theme = context.pt;
    return _Contained(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle('experience', data.experienceHeading),
          for (final (i, job) in data.jobs.indexed)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: i == 0
                      ? BorderSide(
                          color: theme.divider,
                          width: theme.borderWidth,
                        )
                      : BorderSide.none,
                  bottom: BorderSide(
                    color: theme.divider,
                    width: theme.borderWidth,
                  ),
                ),
              ),
              child: _JobRow(job: job),
            ),
        ],
      ),
    );
  }
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.job});

  final PortfolioJob job;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final theme = scope.theme;
    // "Senior Flutter Developer · Penguin": the company in a quieter colour.
    final role = context.tr(job.role);
    final split = role.lastIndexOf(' · ');
    final roleStyle = theme
        .style(PortfolioTextRole.link)
        .copyWith(
          fontSize: (theme.style(PortfolioTextRole.link).fontSize ?? 14) * 1.15,
          fontWeight: FontWeight.w700,
        );
    final title = Text.rich(
      TextSpan(
        style: roleStyle,
        children: [
          TextSpan(text: split < 0 ? role : role.substring(0, split)),
          if (split >= 0)
            TextSpan(
              text: role.substring(split),
              style: TextStyle(
                color: theme.secondaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
    final meta = [for (final m in job.meta) context.tr(m)];
    final metaColumn = Column(
      crossAxisAlignment: scope.wide
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        for (final (i, m) in meta.indexed)
          Text(
            m,
            textAlign: scope.wide ? TextAlign.end : TextAlign.start,
            style: theme.style(
              PortfolioTextRole.date,
              color: i == meta.length - 1 ? theme.text : null,
            ),
          ),
      ],
    );
    final url = job.url;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title,
        SizedBox(height: context.s(6)),
        Text(
          context.tr(job.description),
          style: theme.style(PortfolioTextRole.body),
        ),
        if (!scope.wide && meta.isNotEmpty) ...[
          SizedBox(height: context.s(8)),
          Text(meta.join('  ·  '), style: theme.style(PortfolioTextRole.date)),
        ],
      ],
    );
    return _Pressable(
      radius: BorderRadius.circular(context.s(10)),
      onTap: url == null ? null : () => scope.open(url),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: context.s(18),
          horizontal: context.s(4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LogoTile(
              job.logo,
              size: context.s(scope.wide ? 64 : 52),
              fills: job.logoFills,
              fallback: role,
            ),
            SizedBox(width: context.s(18)),
            Expanded(child: body),
            if (scope.wide && meta.isNotEmpty) ...[
              SizedBox(width: context.s(24)),
              metaColumn,
            ],
          ],
        ),
      ),
    );
  }
}

// ── MazenX Studio ─────────────────────────────────────────────────────────

class _Studio extends StatelessWidget {
  const _Studio({required this.games});

  final List<PortfolioProject> games;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final link = data.studioLink;
    return _Contained(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(theme.cardRadius),
            child: AspectRatio(
              aspectRatio: 2.6,
              child: _Picture(data.studioCover),
            ),
          ),
          SizedBox(height: context.s(28)),
          _SectionTitle('studio', data.studioHeading, noteBeside: false),
          if (link != null) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _Btn.link(context, link, kind: PortfolioButtonKind.filled),
            ),
            SizedBox(height: context.s(24)),
          ],
          if (games.isNotEmpty)
            _Grid(children: [for (final g in games) _ProjectCard(project: g)]),
        ],
      ),
    );
  }
}

// ── How I work, and the toolkit ───────────────────────────────────────────

class _About extends StatelessWidget {
  const _About();

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final heading = _SectionTitle('about', data.aboutHeading);
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr(data.aboutLede),
          style: theme
              .style(PortfolioTextRole.body, color: theme.text)
              .copyWith(
                fontSize:
                    (theme.style(PortfolioTextRole.body).fontSize ?? 14) * 1.3,
                height: 1.45,
              ),
        ),
        SizedBox(height: context.s(14)),
        Text(
          context.tr(data.aboutBody),
          style: theme.style(PortfolioTextRole.body),
        ),
        SizedBox(height: context.s(22)),
        Divider(color: theme.divider, height: 1, thickness: theme.borderWidth),
        SizedBox(height: context.s(18)),
        Wrap(
          spacing: context.s(32),
          runSpacing: context.s(16),
          children: [for (final f in data.stats) _Fact(f, big: true)],
        ),
      ],
    );
    return _Band(
      child: _SideBySide(start: heading, end: copy),
    );
  }
}

class _Toolkit extends StatelessWidget {
  const _Toolkit();

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, g) in data.toolGroups.indexed)
          Container(
            padding: EdgeInsets.symmetric(vertical: context.s(14)),
            decoration: BoxDecoration(
              border: Border(
                top: i == 0
                    ? BorderSide(color: theme.divider, width: theme.borderWidth)
                    : BorderSide.none,
                bottom: BorderSide(
                  color: theme.divider,
                  width: theme.borderWidth,
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: context.s(34),
                  child: Text(
                    context.tr(g.number),
                    style: theme.style(
                      PortfolioTextRole.date,
                      color: theme.accent,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(g.title),
                        style: theme
                            .style(PortfolioTextRole.link)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: context.s(4)),
                      // Tool names stay left to right in every language.
                      Text(
                        g.tools.join(' · '),
                        textDirection: TextDirection.ltr,
                        style: theme.style(PortfolioTextRole.caption),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return _Contained(
      child: _SideBySide(
        start: _SectionTitle('toolkit', data.toolkitHeading),
        end: list,
      ),
    );
  }
}

/// A heading beside its content on a wide window, above it on a phone.
class _SideBySide extends StatelessWidget {
  const _SideBySide({required this.start, required this.end});

  final Widget start;
  final Widget end;

  @override
  Widget build(BuildContext context) {
    if (!context.scope.wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [start, end],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: start),
        SizedBox(width: context.s(40)),
        Expanded(flex: 3, child: end),
      ],
    );
  }
}

// ── Languages ─────────────────────────────────────────────────────────────

class _Languages extends StatelessWidget {
  const _Languages();

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final cards = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Grid(
          maxItemWidth: context.s(220),
          children: [
            for (final l in data.spokenLanguages)
              _Card(
                padding: EdgeInsets.all(context.s(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(l.name),
                      style: theme.style(PortfolioTextRole.languageName),
                    ),
                    SizedBox(height: context.s(4)),
                    Text(
                      context.tr(l.level),
                      style: theme.style(PortfolioTextRole.languageLevel),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (data.languagesNote != null) ...[
          SizedBox(height: context.s(12)),
          Text(
            context.tr(data.languagesNote),
            style: theme.style(PortfolioTextRole.caption),
          ),
        ],
      ],
    );
    return _Contained(
      child: _SideBySide(
        start: _SectionTitle('languages', data.languagesHeading),
        end: cards,
      ),
    );
  }
}

// ── Education ─────────────────────────────────────────────────────────────

class _Education extends StatelessWidget {
  const _Education();

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final schools = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle('education', data.educationHeading),
        for (final (i, school) in data.schools.indexed) ...[
          if (i > 0) SizedBox(height: context.s(12)),
          _Card(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LogoTile(
                  school.logo,
                  size: context.s(56),
                  fallback: context.tr(school.title),
                ),
                SizedBox(width: context.s(16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(school.title),
                        style: theme
                            .style(PortfolioTextRole.link)
                            .copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize:
                                  (theme
                                          .style(PortfolioTextRole.link)
                                          .fontSize ??
                                      14) *
                                  1.15,
                            ),
                      ),
                      for (final line in school.lines)
                        Padding(
                          padding: EdgeInsets.only(top: context.s(4)),
                          child: Text(
                            context.tr(line),
                            style: theme.style(PortfolioTextRole.caption),
                          ),
                        ),
                      if (school.link != null) ...[
                        SizedBox(height: context.s(8)),
                        _Btn.link(
                          context,
                          school.link!,
                          kind: PortfolioButtonKind.text,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(theme.cardRadius),
      // Its own shape: the whole photo, nothing cropped.
      child: _Picture(
        data.educationPhoto,
        width: double.infinity,
        fit: BoxFit.fitWidth,
      ),
    );
    return _Contained(
      child: scope.wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: schools),
                SizedBox(width: context.s(32)),
                Expanded(flex: 9, child: photo),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                schools,
                SizedBox(height: context.s(16)),
                photo,
              ],
            ),
    );
  }
}

// ── Honors and certificates ───────────────────────────────────────────────

class _Honors extends StatelessWidget {
  const _Honors();

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle('honors', data.honorsHeading),
        if (data.honorsSubtitle != null) ...[
          Text(
            context.tr(data.honorsSubtitle),
            style: theme
                .style(PortfolioTextRole.link)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: context.s(10)),
        ],
        for (final h in data.honors)
          Padding(
            padding: EdgeInsets.only(bottom: context.s(10)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: context.s(8)),
                  child: Container(
                    width: context.s(6),
                    height: context.s(6),
                    decoration: BoxDecoration(
                      color: theme.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                SizedBox(width: context.s(10)),
                Expanded(
                  child: Text(
                    context.tr(h),
                    style: theme.style(PortfolioTextRole.body),
                  ),
                ),
              ],
            ),
          ),
        if (data.certificates.isNotEmpty) ...[
          SizedBox(height: context.s(12)),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr(data.certificatesTitle),
                  style: theme
                      .style(PortfolioTextRole.link)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: context.s(10)),
                Wrap(
                  spacing: context.s(18),
                  runSpacing: context.s(4),
                  children: [
                    for (final c in data.certificates)
                      _Btn.link(context, c, kind: PortfolioButtonKind.text),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
    final gallery = _Gallery(photos: data.honorPhotos);
    return _Contained(
      child: scope.wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: text),
                SizedBox(width: context.s(28)),
                Expanded(child: gallery),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                text,
                SizedBox(height: context.s(18)),
                gallery,
              ],
            ),
    );
  }
}

/// The ceremony photos: wide ones across, the others in pairs.
class _Gallery extends StatelessWidget {
  const _Gallery({required this.photos});

  final List<PortfolioPhoto> photos;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final gap = theme.gridGap * 0.7;
    Widget photo(PortfolioPhoto p, double ratio) => ClipRRect(
      borderRadius: BorderRadius.circular(theme.imageRadius),
      child: AspectRatio(aspectRatio: ratio, child: _Picture(p.image)),
    );
    final rows = <Widget>[];
    final pending = <PortfolioPhoto>[];
    void flush() {
      if (pending.isEmpty) return;
      rows.add(
        Row(
          children: [
            for (final (i, p) in pending.indexed) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(child: photo(p, 4 / 5)),
            ],
            if (pending.length == 1) ...[
              SizedBox(width: gap),
              const Expanded(child: SizedBox()),
            ],
          ],
        ),
      );
      pending.clear();
    }

    for (final p in photos) {
      if (p.wide) {
        flush();
        rows.add(photo(p, 16 / 10));
      } else {
        pending.add(p);
        if (pending.length == 2) flush();
      }
    }
    flush();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) SizedBox(height: gap),
          r,
        ],
      ],
    );
  }
}

// ── Support (store rules: see PortfolioSupport) ───────────────────────────

class _Support extends StatelessWidget {
  const _Support({required this.mode});

  final PortfolioSupport mode;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    // A slim band, like the site: it usually sits above the portfolio, so
    // the work still shows on the first screen.
    final title = _SectionTitle(
      'support',
      PortfolioHeading(
        eyebrow: data.supportHeading.eyebrow,
        title: data.supportHeading.title,
      ),
      noteBeside: false,
      titleScale: 0.72,
    );
    final note = Text(
      context.tr(data.supportHeading.note),
      style: theme.style(PortfolioTextRole.body),
    );
    final Widget tips = mode == PortfolioSupport.links
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (k, l) in data.supportLinks.indexed) ...[
                if (k > 0) SizedBox(width: context.s(12)),
                SizedBox(
                  width: context.s(210),
                  child: _SupportLink(link: l, compact: true),
                ),
              ],
            ],
          )
        : ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.s(620)),
            child: scope.config.supportBuilder!(context),
          );
    final band = LayoutBuilder(
      builder: (context, box) {
        // The app's own tiers are a tall panel: on a wide window it sits
        // beside the title and note, both from the top, in a centred column,
        // instead of a slim column at the window's edge.
        if (mode == PortfolioSupport.custom && box.maxWidth >= context.s(900)) {
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.s(1240)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        title,
                        SizedBox(height: context.s(12)),
                        note,
                      ],
                    ),
                  ),
                  SizedBox(width: context.s(48)),
                  Expanded(flex: 6, child: tips),
                ],
              ),
            ),
          );
        }
        // One row when there's room for it; stacked otherwise.
        if (box.maxWidth >= context.s(1000)) {
          return Row(
            children: [
              // The title only as wide as its words, so the gaps on both
              // sides of the note match.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.s(280)),
                child: IntrinsicWidth(child: title),
              ),
              SizedBox(width: context.s(40)),
              Expanded(child: note),
              SizedBox(width: context.s(40)),
              tips,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title,
            SizedBox(height: context.s(10)),
            note,
            SizedBox(height: context.s(14)),
            if (mode == PortfolioSupport.links)
              Wrap(
                spacing: context.s(12),
                runSpacing: context.s(12),
                children: [
                  for (final l in data.supportLinks)
                    SizedBox(
                      width: context.s(230),
                      child: _SupportLink(link: l, compact: true),
                    ),
                ],
              )
            else
              tips,
          ],
        );
      },
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.divider, width: theme.borderWidth),
        ),
      ),
      // The window's whole width (no content column), so the note spreads
      // out instead of wrapping.
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.s(scope.wide ? 32 : 18),
          vertical: context.s(18),
        ),
        child: band,
      ),
    );
  }
}

/// [PortfolioSupportStyle.fullScreen]: the whole first screen, centred, with
/// a "See my work" button and a bouncing arrow that scroll to [next].
class _SupportScreen extends StatelessWidget {
  const _SupportScreen({required this.mode, required this.next});

  final PortfolioSupport mode;

  /// The anchor of the section after this one.
  final String next;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final gutter = context.s(scope.wide ? 32 : 18);
    final buttonArea = context.s(132);
    final screen = scope.height - scope.headerHeight;
    final icon = theme.icon('section.support');
    const seeKey = 'support_see_work';
    final see = scope.tr(const PortfolioString.key(seeKey));
    void goOn() => scope.open('#$next');
    final content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: context.s(720)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (data.photo != null) ...[
            Container(
              width: context.s(132),
              height: context.s(132),
              padding: EdgeInsets.all(context.s(4)),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: theme.accent, width: context.s(2.5)),
                boxShadow: [
                  BoxShadow(
                    color: theme.accent.withValues(
                      alpha: theme.isDark ? 0.35 : 0.18,
                    ),
                    blurRadius: context.s(28),
                  ),
                ],
              ),
              child: ClipOval(child: _Picture(data.photo)),
            ),
            SizedBox(height: context.s(22)),
          ],
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: context.s(15), color: theme.accent),
                SizedBox(width: context.s(7)),
              ],
              Flexible(
                child: Text(
                  context.tr(data.supportHeading.eyebrow),
                  textAlign: TextAlign.center,
                  style: theme.style(PortfolioTextRole.eyebrow),
                ),
              ),
            ],
          ),
          SizedBox(height: context.s(12)),
          _Accented(
            data.supportHeading.title,
            role: PortfolioTextRole.heroName,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: context.s(18)),
          Text(
            context.tr(data.supportHeading.note),
            textAlign: TextAlign.center,
            style: theme.style(PortfolioTextRole.body),
          ),
          SizedBox(height: context.s(28)),
          if (mode == PortfolioSupport.links)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: context.s(14),
              runSpacing: context.s(14),
              children: [
                for (final l in data.supportLinks)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: context.s(320)),
                    child: _SupportLink(link: l),
                  ),
              ],
            )
          else
            scope.config.supportBuilder!(context),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: gutter),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (screen - buttonArea).clamp(0, double.infinity),
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(top: context.s(32)),
                child: content,
              ),
            ),
          ),
          SizedBox(
            height: buttonArea,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Btn(
                  label: see == seeKey ? 'See my work' : see,
                  kind: PortfolioButtonKind.outlined,
                  onPressed: goOn,
                ),
                SizedBox(height: context.s(6)),
                _BouncingArrow(onTap: goOn),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A down arrow that bobs (still when the theme doesn't animate).
class _BouncingArrow extends StatefulWidget {
  const _BouncingArrow({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_BouncingArrow> createState() => _BouncingArrowState();
}

class _BouncingArrowState extends State<_BouncingArrow>
    with SingleTickerProviderStateMixin {
  late final _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        context.pt.animate && !MediaQuery.disableAnimationsOf(context);
    if (animate && !_bob.isAnimating) {
      _bob.repeat(reverse: true);
    } else if (!animate) {
      _bob.stop();
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    return _Pressable(
      radius: BorderRadius.circular(context.s(24)),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _bob,
        builder: (context, child) => Transform.translate(
          offset: Offset(
            0,
            Curves.easeInOut.transform(_bob.value) * context.s(8),
          ),
          child: child,
        ),
        child: Padding(
          padding: EdgeInsets.all(context.s(6)),
          child: Icon(
            Icons.keyboard_double_arrow_down_rounded,
            size: context.s(30),
            color: theme.accent,
          ),
        ),
      ),
    );
  }
}

class _SupportLink extends StatelessWidget {
  const _SupportLink({required this.link, this.compact = false});

  final PortfolioLink link;

  /// Less padding, for the slim band.
  final bool compact;

  /// The page's filled button (fill, text colour, radius and hover), with the
  /// region ("In Egypt") as a small line above the name, like the site.
  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final fg = theme.buttonText;
    final label = theme.style(PortfolioTextRole.button, color: fg);
    final icon = theme.icon(link.icon);
    return _Pressable(
      radius: BorderRadius.circular(theme.buttonRadius),
      color: theme.buttonBackground,
      onTap: () => context.scope.open(link.url),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.s(compact ? 18 : 22),
          vertical: context.s(compact ? 9 : 12),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: fg, size: context.s(18)),
              SizedBox(width: context.s(10)),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (link.caption != null)
                    Text(
                      context.tr(link.caption),
                      style: theme.style(
                        PortfolioTextRole.cardSubtitle,
                        color: fg.withValues(alpha: 0.8),
                      ),
                    ),
                  Text(context.tr(link.text), style: label),
                ],
              ),
            ),
            SizedBox(width: context.s(10)),
            Text(_arrow(context), style: label),
          ],
        ),
      ),
    );
  }
}

// ── Contact and footer ────────────────────────────────────────────────────

class _Contact extends StatefulWidget {
  const _Contact();

  @override
  State<_Contact> createState() => _ContactState();
}

class _ContactState extends State<_Contact> {
  bool _copied = false;

  Future<void> _copy(String email) async {
    await Clipboard.setData(ClipboardData(text: email));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final override = scope.titleOverrides['contact'];
    final heading = override == null
        ? data.contactHeading
        : PortfolioHeading(
            eyebrow: data.contactHeading.eyebrow,
            title: PortfolioString.literal(override),
          );
    return _Band(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr(heading.eyebrow),
            style: theme.style(PortfolioTextRole.eyebrow),
          ),
          SizedBox(height: context.s(12)),
          _Accented(heading.title, role: PortfolioTextRole.heroName),
          SizedBox(height: context.s(22)),
          _OpenToWork(data.contactOpenToWork),
          SizedBox(height: context.s(16)),
          Wrap(
            spacing: context.s(14),
            runSpacing: context.s(8),
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _Btn(
                label: _ltr(data.email),
                kind: PortfolioButtonKind.text,
                iconName: 'email',
                onPressed: () => scope.open(data.mailto),
              ),
              _Btn(
                label: _copied
                    ? scope.tr(const PortfolioString.key('copied_email'))
                    : context.tr(data.copyEmail),
                iconName: _copied ? 'copied' : 'copy',
                onPressed: () => _copy(data.email),
              ),
              _Btn(
                label: _ltr(data.phoneLabel),
                kind: PortfolioButtonKind.text,
                iconName: 'phone',
                onPressed: () => scope.open('tel:${data.phone}'),
              ),
            ],
          ),
          SizedBox(height: context.s(22)),
          _Buttons([
            for (final (i, l) in data.contactLinks.indexed)
              _Btn.link(
                context,
                l,
                kind: i == 0
                    ? PortfolioButtonKind.filled
                    : PortfolioButtonKind.outlined,
              ),
          ]),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final data = scope.data;
    final theme = scope.theme;
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(context.s(8)),
          child: _Picture(
            data.brandLogo,
            width: context.s(36),
            height: context.s(36),
          ),
        ),
        SizedBox(width: context.s(10)),
        Flexible(
          child: Text(
            context.tr(data.brandName),
            style: theme
                .style(PortfolioTextRole.link)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
    final tagline = Text(
      '${context.tr(data.footerTagline).replaceAll(RegExp(r'[\s·]+$'), '')} · ${DateTime.now().year}',
      style: theme.style(PortfolioTextRole.footer),
    );
    final top = _Btn(
      label: context.tr(data.backToTop),
      iconName: 'top',
      onPressed: () => scope.open('#top'),
    );
    return _Contained(
      vertical: context.s(24),
      child: scope.wide
          ? Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: brand,
                  ),
                ),
                tagline,
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: top,
                  ),
                ),
              ],
            )
          : Column(
              children: [
                brand,
                SizedBox(height: context.s(12)),
                tagline,
                SizedBox(height: context.s(14)),
                top,
              ],
            ),
    );
  }
}
