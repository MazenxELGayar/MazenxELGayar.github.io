part of 'portfolio_page.dart';

// The small building blocks every section uses.

/// What every part of the page reads: the look, the content, the language,
/// and how to open a link.
class _Scope extends InheritedWidget {
  const _Scope({
    required this.theme,
    required this.data,
    required this.language,
    required this.config,
    required this.open,
    required this.wide,
    required this.anchor,
    this.height = 0,
    this.headerHeight = 0,
    this.titleOverrides = const {},
    required super.child,
  });

  /// The app's titles for built-in sections, by anchor (`work`, `contact`).
  final Map<String, String> titleOverrides;

  final PortfolioTheme theme;
  final PortfolioData data;
  final String language;
  final PortfolioConfig config;

  /// Opens a link; `#…` scrolls to that section or project.
  final void Function(String url) open;

  /// A wide window: side-by-side layouts.
  final bool wide;

  /// The key a section or project registers so `#name` links reach it.
  final GlobalKey Function(String name) anchor;

  /// The page's height, and the header's part of it (0 without a header).
  final double height;
  final double headerHeight;

  static _Scope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Scope>()!;

  /// [s] in the page's language (may hold `<em>`).
  String tr(PortfolioString? s) => data.text(s, language);

  @override
  bool updateShouldNotify(_Scope old) =>
      theme != old.theme ||
      data != old.data ||
      language != old.language ||
      config != old.config ||
      wide != old.wide ||
      height != old.height ||
      headerHeight != old.headerHeight ||
      !mapEquals(titleOverrides, old.titleOverrides);
}

extension on BuildContext {
  _Scope get scope => _Scope.of(this);
  PortfolioTheme get pt => _Scope.of(this).theme;

  /// Plain text in the page's language.
  String tr(PortfolioString? s) => _plain(_Scope.of(this).tr(s));
  double s(double v) => _Scope.of(this).theme.size(v);
}

final _em = RegExp(r'<em>(.*?)</em>', dotAll: true);

/// [s] without `<em>` marks.
String _plain(String s) => s.replaceAllMapped(_em, (m) => m[1]!);

/// [s] as spans, the `<em>` parts in [accent].
TextSpan _spans(String s, TextStyle style, Color accent) {
  final spans = <InlineSpan>[];
  var start = 0;
  for (final m in _em.allMatches(s)) {
    if (m.start > start) spans.add(TextSpan(text: s.substring(start, m.start)));
    spans.add(
      TextSpan(
        text: m[1],
        style: TextStyle(color: accent),
      ),
    );
    start = m.end;
  }
  if (start < s.length) spans.add(TextSpan(text: s.substring(start)));
  return TextSpan(style: style, children: spans);
}

/// A title whose `<em>` part is in the accent colour.
class _Accented extends StatelessWidget {
  const _Accented(
    this.text, {
    required this.role,
    this.textAlign,
    this.scale = 1,
  });

  final PortfolioString? text;
  final PortfolioTextRole role;
  final TextAlign? textAlign;

  /// Times the role's font size.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    var style = theme.style(role);
    if (scale != 1 && style.fontSize != null) {
      style = style.copyWith(fontSize: style.fontSize! * scale);
    }
    return Text.rich(
      _spans(context.scope.tr(text), style, theme.accent),
      textAlign: textAlign,
    );
  }
}

/// Points up and away from the reading direction.
String _arrow(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl ? '↖' : '↗';

/// Keeps an address or number left to right inside right-to-left text.
String _ltr(String s) => '\u2066$s\u2069';

/// Something you can click, tap, or reach with Tab / the D-pad and press
/// Enter / OK on. Shows the focus ring while focused and lightens on hover.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.onTap,
    required this.child,
    required this.radius,
    this.color,
    this.hoverColor,
    this.border,
  });

  final VoidCallback? onTap;
  final Widget child;
  final BorderRadius radius;
  final Color? color;
  final Color? hoverColor;
  final BoxBorder? border;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final enabled = widget.onTap != null;
    final base = widget.color;
    final fill = _hovered
        ? widget.hoverColor ??
              (base == null
                  ? theme.text.withValues(alpha: 0.05)
                  : Color.lerp(base, theme.text, 0.08))
        : base;
    return Semantics(
      button: enabled,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: theme.animate
                ? const Duration(milliseconds: 120)
                : Duration.zero,
            foregroundDecoration: BoxDecoration(
              borderRadius: widget.radius,
              border: _focused
                  ? Border.all(color: theme.focusRing, width: theme.focusWidth)
                  : null,
            ),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: widget.radius,
              border: widget.border,
            ),
            child: ClipRRect(borderRadius: widget.radius, child: widget.child),
          ),
        ),
      ),
    );
  }
}

/// A button: the theme's [PortfolioTheme.buttonBuilder], or a pill.
class _Btn extends StatelessWidget {
  const _Btn({
    required this.label,
    required this.onPressed,
    this.kind = PortfolioButtonKind.outlined,
    this.iconName,
    this.opensOutside = false,
  });

  /// A button for [link]: its text and icon, opening it (or scrolling to it).
  factory _Btn.link(
    BuildContext context,
    PortfolioLink link, {
    PortfolioButtonKind kind = PortfolioButtonKind.outlined,
  }) => _Btn(
    label: context.tr(link.text),
    kind: kind,
    iconName: link.icon == 'section' ? null : link.icon,
    opensOutside:
        !link.isAnchor &&
        !link.url.startsWith('mailto:') &&
        !link.url.startsWith('tel:') &&
        link.icon != 'download',
    onPressed: () => context.scope.open(link.url),
  );

  final String label;
  final VoidCallback onPressed;
  final PortfolioButtonKind kind;
  final String? iconName;
  final bool opensOutside;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final icon = iconName == null ? null : theme.icon(iconName!);
    final builder = theme.buttonBuilder;
    if (builder != null) {
      return builder(
        context,
        PortfolioButtonSpec(
          label: label,
          onPressed: onPressed,
          kind: kind,
          icon: icon,
          iconName: iconName,
          opensOutside: opensOutside,
        ),
      );
    }
    final (Color? bg, Color fg, BoxBorder? border) = switch (kind) {
      PortfolioButtonKind.filled => (
        theme.buttonBackground,
        theme.buttonText,
        null,
      ),
      PortfolioButtonKind.outlined => (
        theme.accent.withValues(alpha: theme.isDark ? 0.12 : 0.07),
        theme.link,
        Border.all(
          color: theme.accent.withValues(alpha: theme.isDark ? 0.55 : 0.4),
          width: theme.borderWidth,
        ),
      ),
      PortfolioButtonKind.text => (null, theme.text, null),
    };
    final style = theme.style(PortfolioTextRole.button, color: fg);
    final textOnly = kind == PortfolioButtonKind.text;
    return _Pressable(
      onTap: onPressed,
      radius: BorderRadius.circular(
        textOnly ? context.s(4) : theme.buttonRadius,
      ),
      color: bg,
      hoverColor: kind == PortfolioButtonKind.outlined
          ? theme.accent.withValues(alpha: theme.isDark ? 0.24 : 0.14)
          : null,
      border: border,
      child: Padding(
        padding: textOnly
            ? EdgeInsets.symmetric(vertical: context.s(4))
            : EdgeInsets.symmetric(
                horizontal: context.s(16),
                vertical: context.s(10),
              ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: (style.fontSize ?? 14) * 1.15, color: fg),
              SizedBox(width: context.s(7)),
            ],
            Flexible(
              child: Text(
                opensOutside ? '$label  ${_arrow(context)}' : label,
                style: textOnly
                    ? style.copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: theme.accent.withValues(alpha: 0.6),
                      )
                    : style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row of buttons that wraps.
class _Buttons extends StatelessWidget {
  const _Buttons(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: context.s(8), runSpacing: context.s(8), children: children);
}

/// A small label pill: the theme's [PortfolioTheme.chipBuilder], or a pill.
class _Chip extends StatelessWidget {
  const _Chip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final builder = theme.chipBuilder;
    if (builder != null) return builder(context, label);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.s(10),
        vertical: context.s(5),
      ),
      decoration: BoxDecoration(
        color: theme.chipBackground,
        borderRadius: BorderRadius.circular(theme.chipRadius),
        border: Border.all(color: theme.divider, width: theme.borderWidth),
      ),
      child: Text(label, style: theme.style(PortfolioTextRole.chip)),
    );
  }
}

/// A card: the surface, a hairline border, rounded corners, a soft shadow.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: padding ?? theme.cardPadding,
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(theme.cardRadius),
        border: Border.all(color: theme.cardBorder, width: theme.borderWidth),
        boxShadow: theme.cardShadow,
      ),
      child: child,
    );
  }
}

/// A picture from the site, with the bundled copy while it loads, on error
/// and offline.
class _Picture extends StatelessWidget {
  const _Picture(
    this.image, {
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
  });

  final PortfolioImage? image;
  final BoxFit fit;
  final double? width;
  final double? height;

  /// Used when the image doesn't give its own `align` (older JSON).
  final Alignment alignment;

  static const _package = 'mazenx_portfolio';

  @override
  Widget build(BuildContext context) {
    final img = image;
    if (img == null) return SizedBox(width: width, height: height);
    final scope = context.scope;
    final theme = scope.theme;
    final dark = theme.isDark;
    final path = img.pathFor(dark: dark);
    final alignment = PortfolioImage.alignmentOf(img.align) ?? this.alignment;
    final asset = 'assets/images/${PortfolioImage.bundledName(path)}';
    final url = scope.config.networkImages && !path.endsWith('.svg')
        ? scope.data.url(path)
        : null;
    final color = dark && img.darkTint == 'white'
        ? theme.text
        : !dark && img.lightTint == 'ink'
        ? theme.text
        : null;
    Widget bundled() => Image.asset(
      asset,
      package: _package,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      semanticLabel: img.alt,
      excludeFromSemantics: img.alt == null,
      errorBuilder: (_, _, _) => SizedBox(width: width, height: height),
    );
    final picture = url == null
        ? bundled()
        : Image.network(
            url,
            width: width,
            height: height,
            fit: fit,
            alignment: alignment,
            color: color,
            colorBlendMode: color == null ? null : BlendMode.srcIn,
            semanticLabel: img.alt,
            excludeFromSemantics: img.alt == null,
            loadingBuilder: (_, child, progress) =>
                progress == null ? child : bundled(),
            errorBuilder: (_, _, _) => bundled(),
          );
    final builder = theme.imageBuilder;
    if (builder == null) return picture;
    return builder(
      context,
      PortfolioImageSpec(
        url: url,
        asset: asset,
        package: _package,
        fit: fit,
        alignment: alignment,
        width: width,
        height: height,
        color: color,
        semanticLabel: img.alt,
        defaultImage: picture,
      ),
    );
  }
}

/// A square tile with a logo, whole on a faint tile or edge to edge when
/// [fills] (a picture with its own background).
class _LogoTile extends StatelessWidget {
  const _LogoTile(
    this.image, {
    required this.size,
    this.fills = false,
    this.fallback,
  });

  final PortfolioImage? image;
  final double size;
  final bool fills;

  /// Shown when there is no picture: the first letter of the name.
  final String? fallback;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      padding: fills ? EdgeInsets.zero : EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        color: theme.isDark
            ? theme.text.withValues(alpha: 0.05)
            : theme.surface,
        borderRadius: BorderRadius.circular(size * 0.22),
        border: Border.all(color: theme.cardBorder, width: theme.borderWidth),
      ),
      child: image == null
          ? Center(
              child: Text(
                (fallback ?? '').characters.take(1).toString(),
                style: theme.style(
                  PortfolioTextRole.cardTitle,
                  color: theme.accent,
                ),
              ),
            )
          : _Picture(image, fit: fills ? BoxFit.cover : BoxFit.contain),
    );
  }
}

/// Centres a section's content in the readable column, with the gutter.
class _Contained extends StatelessWidget {
  const _Contained({required this.child, this.vertical});

  final Widget child;

  /// Space above and below. Default: the theme's section spacing.
  final double? vertical;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final gutter = context.s(context.scope.wide ? 32 : 18);
    final v = vertical ?? theme.sectionSpacing / 2;
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, v, gutter, v),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: theme.contentMaxWidth),
          child: child,
        ),
      ),
    );
  }
}

/// A full-width band: the surface with a soft accent glow and hairlines, like
/// the site's "How I work" and "Contact".
class _Band extends StatelessWidget {
  const _Band({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.isDark ? theme.background : theme.surface,
        gradient: RadialGradient(
          center: const AlignmentDirectional(
            0.7,
            1.2,
          ).resolve(Directionality.of(context)),
          radius: 1.1,
          colors: [
            theme.accent.withValues(alpha: theme.isDark ? 0.2 : 0.1),
            theme.accent.withValues(alpha: 0),
          ],
        ),
        border: Border.symmetric(
          horizontal: BorderSide(
            color: theme.divider,
            width: theme.borderWidth,
          ),
        ),
      ),
      child: _Contained(child: child),
    );
  }
}

/// A section's eyebrow, title (accent part coloured) and note: the theme's
/// [PortfolioTheme.sectionTitleBuilder], or the site's look.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(
    this.section,
    PortfolioHeading heading, {
    this.noteBeside = true,
    this.icon,
    this.titleScale = 1,
  }) : _heading = heading;

  /// Times the section title's size (the support band's is smaller).
  final double titleScale;

  final String section;
  final PortfolioHeading _heading;

  /// Replaces the theme's icon for this section.
  final IconData? icon;

  /// On a wide window, put the note beside the title (the site's layout).
  final bool noteBeside;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final theme = scope.theme;
    final override = scope.titleOverrides[section];
    final heading = override == null
        ? _heading
        : PortfolioHeading(
            eyebrow: _heading.eyebrow,
            title: PortfolioString.literal(override),
            note: _heading.note,
          );
    final eyebrow = heading.eyebrow == null
        ? null
        : context.tr(heading.eyebrow);
    final note = heading.note == null ? null : context.tr(heading.note);
    final icon = this.icon ?? theme.icon('section.$section');
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (eyebrow != null)
          Padding(
            padding: EdgeInsets.only(bottom: context.s(10)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: context.s(15), color: theme.accent),
                  SizedBox(width: context.s(7)),
                ],
                Flexible(
                  child: Text(
                    eyebrow,
                    style: theme.style(PortfolioTextRole.eyebrow),
                  ),
                ),
              ],
            ),
          ),
        _Accented(
          heading.title,
          role: PortfolioTextRole.sectionTitle,
          scale: titleScale,
        ),
      ],
    );
    final noteText = note == null
        ? null
        : Text(note, style: theme.style(PortfolioTextRole.sectionSubtitle));
    final Widget layout;
    if (noteText != null && noteBeside && scope.wide) {
      layout = Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(flex: 3, child: title),
          SizedBox(width: context.s(32)),
          Expanded(flex: 2, child: noteText),
        ],
      );
    } else {
      layout = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          if (noteText != null) ...[SizedBox(height: context.s(12)), noteText],
        ],
      );
    }
    final defaultTitle = Padding(
      padding: EdgeInsets.only(bottom: context.s(24)),
      child: layout,
    );
    final builder = theme.sectionTitleBuilder;
    if (builder == null) return defaultTitle;
    final raw = scope.tr(heading.title);
    final accent = _em.allMatches(raw).map((m) => m[1]).join();
    return builder(
      context,
      PortfolioSectionTitleSpec(
        section: section,
        eyebrow: eyebrow,
        title: raw.replaceAll(_em, '').trim(),
        accent: accent,
        note: note,
        defaultTitle: defaultTitle,
      ),
    );
  }
}

/// The "open to remote roles" pill with its pulsing dot.
class _OpenToWork extends StatelessWidget {
  const _OpenToWork(this.text);

  final PortfolioString? text;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.s(12),
        vertical: context.s(6),
      ),
      decoration: BoxDecoration(
        color: theme.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(theme.chipRadius),
        border: Border.all(
          color: theme.accent.withValues(alpha: 0.35),
          width: theme.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: context.s(8),
            height: context.s(8),
            decoration: BoxDecoration(
              color: theme.accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: theme.accent.withValues(alpha: 0.45),
                  blurRadius: context.s(6),
                ),
              ],
            ),
          ),
          SizedBox(width: context.s(8)),
          Flexible(
            child: Text(
              context.tr(text),
              style: theme
                  .style(PortfolioTextRole.chip, color: theme.link)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// A number with its label: "7 apps" (small) or the big about stats.
class _Fact extends StatelessWidget {
  const _Fact(this.fact, {this.big = false});

  final PortfolioFact fact;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final number = theme.style(PortfolioTextRole.statNumber);
    if (big) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.s(170)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.tr(fact.value), style: number),
            SizedBox(height: context.s(4)),
            Text(
              context.tr(fact.label),
              style: theme.style(PortfolioTextRole.statLabel),
            ),
          ],
        ),
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: context.tr(fact.value),
            style: number.copyWith(fontSize: (number.fontSize ?? 44) * 0.5),
          ),
          const TextSpan(text: ' '),
          TextSpan(
            text: context.tr(fact.label),
            style: theme.style(PortfolioTextRole.body, color: theme.text),
          ),
        ],
      ),
    );
  }
}

/// Cards in columns at most [PortfolioTheme.gridMaxItemWidth] wide (one on
/// phones).
class _Grid extends StatelessWidget {
  const _Grid({required this.children, this.maxItemWidth});

  final List<Widget> children;
  final double? maxItemWidth;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final gap = theme.gridGap;
    final max = maxItemWidth ?? theme.gridMaxItemWidth;
    return LayoutBuilder(
      builder: (context, box) {
        final columns = ((box.maxWidth + gap) / (max + gap)).ceil().clamp(1, 4);
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += columns) {
          final row = children.sublist(
            i,
            (i + columns).clamp(0, children.length),
          );
          rows.add(
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = 0; j < columns; j++) ...[
                    if (j > 0) SizedBox(width: gap),
                    Expanded(child: j < row.length ? row[j] : const SizedBox()),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

/// Grows and shrinks its child smoothly (or not, without motion).
class _Expand extends StatelessWidget {
  const _Expand({required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    return AnimatedSize(
      duration: theme.animate ? theme.animationDuration : Duration.zero,
      curve: Curves.easeOutCubic,
      alignment: AlignmentDirectional.topStart,
      child: open ? child : const SizedBox(width: double.infinity),
    );
  }
}

/// The site's header, pinned at the top: brand, section links, language menu,
/// light / dark switch and "Let's talk". On narrow windows the links fold into
/// a menu and the controls shrink to icons.
class _Header extends StatelessWidget {
  const _Header({
    super.key,
    required this.barKey,
    required this.nav,
    this.showLogo = true,
    this.onBack,
    this.onLanguage,
    this.onDark,
  });

  final GlobalKey barKey;
  final List<PortfolioLink> nav;

  /// The logo (and name), which scrolls to the top.
  final bool showLogo;

  /// Null: no back arrow.
  final VoidCallback? onBack;

  /// Null: no language menu.
  final ValueChanged<String>? onLanguage;

  /// Null: no light / dark switch.
  final ValueChanged<bool>? onDark;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final theme = scope.theme;
    final data = scope.data;
    final links = [
      for (final l in nav)
        if (l.anchor != 'contact') l,
    ];
    final cta = nav.where((l) => l.anchor == 'contact').firstOrNull;
    return Container(
      key: barKey,
      decoration: BoxDecoration(
        color: theme.background,
        border: Border(
          bottom: BorderSide(color: theme.divider, width: theme.borderWidth),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: context.s(18)),
      child: LayoutBuilder(
        builder: (context, box) {
          final full = box.maxWidth >= context.s(1080);
          final showName = box.maxWidth >= context.s(520);
          final gap = SizedBox(width: context.s(8));
          return Row(
            children: [
              if (onBack != null) ...[
                _Pressable(
                  radius: BorderRadius.circular(context.s(10)),
                  onTap: onBack!,
                  child: Padding(
                    padding: EdgeInsets.all(context.s(8)),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: context.s(24),
                      color: theme.text,
                      semanticLabel: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                    ),
                  ),
                ),
                SizedBox(width: context.s(6)),
              ],
              if (showLogo)
                _Pressable(
                  radius: BorderRadius.circular(context.s(10)),
                  onTap: () => scope.open('#top'),
                  child: Padding(
                    padding: EdgeInsets.all(context.s(4)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(context.s(9)),
                          child: _Picture(
                            data.brandLogo,
                            width: context.s(38),
                            height: context.s(38),
                          ),
                        ),
                        if (showName) ...[
                          SizedBox(width: context.s(10)),
                          Text(
                            context.tr(data.brandName),
                            style: theme
                                .style(PortfolioTextRole.link)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: full
                    ? Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final l in links)
                                _Pressable(
                                  radius: BorderRadius.circular(context.s(8)),
                                  onTap: () => scope.open(l.url),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: context.s(12),
                                      vertical: context.s(8),
                                    ),
                                    child: Text(
                                      context.tr(l.text),
                                      style: theme
                                          .style(PortfolioTextRole.link)
                                          .copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              if (onLanguage != null) ...[
                gap,
                _LanguageMenu(onChanged: onLanguage!, compact: !full),
              ],
              if (onDark != null) ...[
                gap,
                _ThemeSwitch(onChanged: onDark!, compact: !full),
              ],
              if (full && cta != null) ...[
                SizedBox(width: context.s(12)),
                _Btn.link(context, cta, kind: PortfolioButtonKind.filled),
              ],
              if (!full && (links.isNotEmpty || cta != null)) ...[
                gap,
                _NavMenu(links: [...links, ?cta]),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// The look of the header's menus: the page's surface and border.
MenuStyle _menuStyle(PortfolioTheme theme) => MenuStyle(
  backgroundColor: WidgetStatePropertyAll(theme.surface),
  surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
  elevation: const WidgetStatePropertyAll(8),
  shadowColor: WidgetStatePropertyAll(
    Colors.black.withValues(alpha: theme.isDark ? 0.6 : 0.2),
  ),
  shape: WidgetStatePropertyAll(
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(theme.cardRadius * 0.8),
      side: BorderSide(color: theme.cardBorder, width: theme.borderWidth),
    ),
  ),
  padding: WidgetStatePropertyAll(EdgeInsets.all(theme.size(6))),
);

ButtonStyle _menuItemStyle(PortfolioTheme theme) => ButtonStyle(
  foregroundColor: WidgetStatePropertyAll(theme.text),
  overlayColor: WidgetStatePropertyAll(theme.accent.withValues(alpha: 0.12)),
  textStyle: WidgetStatePropertyAll(theme.style(PortfolioTextRole.link)),
  padding: WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: theme.size(12), vertical: theme.size(8)),
  ),
  shape: WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(theme.size(8))),
  ),
);

/// A pill in the header (language, light / dark, menu).
class _HeaderPill extends StatelessWidget {
  const _HeaderPill({required this.onTap, required this.children, this.label});

  final VoidCallback onTap;
  final List<Widget> children;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    return Semantics(
      label: label,
      child: _Pressable(
        radius: BorderRadius.circular(theme.chipRadius),
        border: Border.all(color: theme.cardBorder, width: theme.borderWidth),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.s(12),
            vertical: context.s(8),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }
}

/// The language menu: the language's own name and its code.
class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({required this.onChanged, required this.compact});

  final ValueChanged<String> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final theme = scope.theme;
    final names = scope.data.languageNames;
    final current = scope.language;
    Widget badge(String code, {required bool active}) => Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.s(6),
        vertical: context.s(2),
      ),
      decoration: BoxDecoration(
        color: active ? theme.buttonBackground : theme.chipBackground,
        borderRadius: BorderRadius.circular(context.s(20)),
      ),
      child: Text(
        code.toUpperCase(),
        style: theme
            .style(
              PortfolioTextRole.caption,
              color: active ? theme.buttonText : theme.text,
            )
            .copyWith(
              fontWeight: FontWeight.w700,
              fontSize: theme.fontSize(10),
            ),
      ),
    );
    return MenuAnchor(
      style: _menuStyle(theme),
      menuChildren: [
        for (final code in scope.data.languages)
          MenuItemButton(
            style: _menuItemStyle(theme),
            onPressed: () => onChanged(code),
            leadingIcon: badge(code, active: code == current),
            trailingIcon: code == current
                ? Icon(
                    Icons.check_rounded,
                    size: context.s(16),
                    color: theme.accent,
                  )
                : null,
            child: Text(names[code] ?? code.toUpperCase()),
          ),
      ],
      builder: (context, controller, _) => _HeaderPill(
        label: names[current] ?? current,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
        children: [
          Icon(
            Icons.language_rounded,
            size: context.s(16),
            color: theme.accent,
          ),
          SizedBox(width: context.s(6)),
          if (!compact) ...[
            Text(
              names[current] ?? current,
              style: theme
                  .style(PortfolioTextRole.link)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(width: context.s(6)),
          ],
          badge(current, active: true),
          Icon(
            Icons.expand_more_rounded,
            size: context.s(16),
            color: theme.accent,
          ),
        ],
      ),
    );
  }
}

/// The light / dark switch.
class _ThemeSwitch extends StatelessWidget {
  const _ThemeSwitch({required this.onChanged, required this.compact});

  final ValueChanged<bool> onChanged;
  final bool compact;

  /// "◐ Dark mode" → "Dark mode": the switch draws its own icon.
  static String _label(String s) =>
      s.replaceFirst(RegExp(r'^[^\p{L}\p{N}]+', unicode: true), '');

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final theme = scope.theme;
    final dark = theme.isDark;
    final label = _label(
      context.tr(dark ? scope.data.lightModeLabel : scope.data.darkModeLabel),
    );
    return _HeaderPill(
      label: label,
      onTap: () => onChanged(!dark),
      children: [
        Icon(
          dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          size: context.s(16),
          color: theme.accent,
        ),
        if (!compact) ...[
          SizedBox(width: context.s(6)),
          Text(
            label,
            style: theme
                .style(PortfolioTextRole.link)
                .copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
  }
}

/// The section links, folded into a menu on narrow windows.
class _NavMenu extends StatelessWidget {
  const _NavMenu({required this.links});

  final List<PortfolioLink> links;

  @override
  Widget build(BuildContext context) {
    final scope = context.scope;
    final theme = scope.theme;
    return MenuAnchor(
      style: _menuStyle(theme),
      menuChildren: [
        for (final l in links)
          MenuItemButton(
            style: _menuItemStyle(theme),
            onPressed: () => scope.open(l.url),
            leadingIcon: theme.icon('section.${l.anchor}') == null
                ? null
                : Icon(
                    theme.icon('section.${l.anchor}'),
                    size: context.s(16),
                    color: theme.accent,
                  ),
            child: Text(context.tr(l.text)),
          ),
      ],
      builder: (context, controller, _) => _HeaderPill(
        label: 'Menu',
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
        children: [
          Icon(
            controller.isOpen ? Icons.close_rounded : Icons.menu_rounded,
            size: context.s(18),
            color: theme.text,
          ),
        ],
      ),
    );
  }
}

/// An app's own section, drawn like the built-in ones.
class _CustomSection extends StatelessWidget {
  const _CustomSection(this.section);

  final PortfolioCustomSection section;

  @override
  Widget build(BuildContext context) {
    final theme = context.pt;
    final eyebrow = section.eyebrow;
    return _Contained(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(
            section.id,
            PortfolioHeading(
              eyebrow: eyebrow == null
                  ? null
                  : PortfolioString.literal(eyebrow),
              title: PortfolioString.literal(section.title),
            ),
            icon: section.icon,
          ),
          section.builder(context, theme),
        ],
      ),
    );
  }
}
