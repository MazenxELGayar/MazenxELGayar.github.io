import 'package:flutter/material.dart';

import 'data.dart';

/// Builds a button in the app's own style. It must be focusable and react to
/// Enter / OK (the app's buttons usually are).
typedef PortfolioButtonBuilder =
    Widget Function(BuildContext context, PortfolioButtonSpec button);

/// Builds a small label pill ("Flutter", "PART-TIME").
typedef PortfolioChipBuilder =
    Widget Function(BuildContext context, String label);

/// Builds a picture, e.g. with the app's cached image widget.
typedef PortfolioImageBuilder =
    Widget Function(BuildContext context, PortfolioImageSpec image);

/// Builds a section's heading.
typedef PortfolioSectionTitleBuilder =
    Widget Function(BuildContext context, PortfolioSectionTitleSpec title);

/// Builds a project or game card. [defaultCard] is the package's own card,
/// to wrap or to ignore.
typedef PortfolioProjectCardBuilder =
    Widget Function(
      BuildContext context,
      PortfolioProject project,
      Widget defaultCard,
    );

/// What a [PortfolioButtonBuilder] draws.
@immutable
class PortfolioButtonSpec {
  const PortfolioButtonSpec({
    required this.label,
    required this.onPressed,
    this.kind = PortfolioButtonKind.outlined,
    this.icon,
    this.iconName,
    this.opensOutside = false,
  });

  final String label;
  final VoidCallback onPressed;
  final PortfolioButtonKind kind;
  final IconData? icon;

  /// The icon's name in [PortfolioTheme.icons] (`github`, `store`…).
  final String? iconName;

  /// It opens a page or app outside this one (the default draws ↗).
  final bool opensOutside;
}

/// How strong a button looks.
enum PortfolioButtonKind {
  /// The main action: filled with the accent.
  filled,

  /// Outlined in the accent.
  outlined,

  /// Quiet: text only, underlined.
  text,
}

/// What a [PortfolioImageBuilder] draws.
@immutable
class PortfolioImageSpec {
  const PortfolioImageSpec({
    required this.url,
    required this.asset,
    required this.package,
    required this.fit,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.color,
    this.semanticLabel,
    required this.defaultImage,
  });

  /// The picture on the site, or null to show only the bundled copy (offline
  /// mode, or a format Flutter can't draw).
  final String? url;

  /// The bundled copy (`assets/images/x.webp`), inside [package].
  final String asset;
  final String package;
  final BoxFit fit;

  /// Which part of the picture stays in view when [fit] crops it (the
  /// education photo keeps the top, so heads aren't cut off).
  final Alignment alignment;
  final double? width;
  final double? height;

  /// Draw the picture in this one colour (a white logo on a dark page).
  final Color? color;
  final String? semanticLabel;

  /// The package's own picture: the site's copy with the bundled one while
  /// loading and on error.
  final Widget defaultImage;
}

/// What a [PortfolioSectionTitleBuilder] draws.
@immutable
class PortfolioSectionTitleSpec {
  const PortfolioSectionTitleSpec({
    required this.section,
    required this.eyebrow,
    required this.title,
    required this.accent,
    required this.note,
    required this.defaultTitle,
  });

  /// `work`, `experience`, `studio`, `about`, `toolkit`, `languages`,
  /// `education`, `honors`, `support`, `contact`.
  final String section;
  final String? eyebrow;

  /// The title without its accent part.
  final String title;

  /// The accent part ("release.", "."), drawn in the accent colour by
  /// default; empty when there is none.
  final String accent;
  final String? note;
  final Widget defaultTitle;
}

/// Each kind of text on the page, for [PortfolioTheme.style].
enum PortfolioTextRole {
  heroName,
  heroTagline,
  eyebrow,
  sectionTitle,
  sectionSubtitle,
  cardTitle,
  cardSubtitle,
  body,
  caption,
  chip,
  button,
  link,
  statNumber,
  statLabel,
  date,
  languageName,
  languageLevel,
  footer,
}

/// The portfolio's look: colours, fonts, text styles, shapes, spacing, icons,
/// motion, and builders that swap whole widgets for the app's own.
///
/// Start from [PortfolioTheme.new] (four colours, the rest derived),
/// [PortfolioTheme.myflixDark] / [PortfolioTheme.myflixLight], or
/// [PortfolioTheme.fromMaterial], then [copyWith] what you need. Design
/// sizes go through [size] (spacing, radii, pictures) and [fontSize] (text),
/// so an app can plug in its own scaling (ScreenUtil's `.r` and `.sp`).
@immutable
class PortfolioTheme {
  /// A theme from four colours; every other colour is derived from them.
  factory PortfolioTheme({
    required Color accent,
    required Color background,
    required Color surface,
    required Color text,
    List<Color>? accentGradient,
    Color? cardBorder,
    Color? secondaryText,
    Color? muted,
    Color? link,
    Color? chipBackground,
    Color? chipText,
    Color? divider,
    Color? buttonBackground,
    Color? buttonText,
    Color? focusRing,
    String? fontFamily,
    String? displayFontFamily,
    TextStyle? bodyStyle,
    TextStyle? displayStyle,
    double textScale = 1,
    double Function(double designSize)? size,
    double Function(double designSize)? fontSize,
    double Function(double designSize)? displayFontSize,
    Map<PortfolioTextRole, TextStyle> styles = const {},
    double? cardRadius,
    double? chipRadius,
    double? buttonRadius,
    double? imageRadius,
    double? avatarSize,
    double? sectionSpacing,
    EdgeInsetsGeometry? cardPadding,
    EdgeInsetsGeometry? pagePadding,
    double? gridMaxItemWidth,
    double? gridGap,
    double contentMaxWidth = 1120,
    double? borderWidth,
    double? focusWidth,
    List<BoxShadow>? cardShadow,
    Map<String, IconData> icons = const {},
    bool showIcons = true,
    bool animate = true,
    Duration animationDuration = const Duration(milliseconds: 220),
    PortfolioButtonBuilder? buttonBuilder,
    PortfolioChipBuilder? chipBuilder,
    PortfolioImageBuilder? imageBuilder,
    PortfolioSectionTitleBuilder? sectionTitleBuilder,
    PortfolioProjectCardBuilder? projectCardBuilder,
  }) {
    final s = size ?? _identity;
    final dark = background.computeLuminance() < 0.4;
    return PortfolioTheme.raw(
      accent: accent,
      accentGradient:
          accentGradient ??
          [
            accent,
            Color.lerp(accent, dark ? Colors.white : Colors.black, 0.18)!,
          ],
      background: background,
      surface: surface,
      cardBorder: cardBorder ?? text.withValues(alpha: dark ? 0.1 : 0.12),
      text: text,
      secondaryText: secondaryText ?? text.withValues(alpha: 0.72),
      muted: muted ?? text.withValues(alpha: 0.52),
      link: link ?? (dark ? Color.lerp(accent, Colors.white, 0.3)! : accent),
      chipBackground: chipBackground ?? text.withValues(alpha: 0.06),
      chipText: chipText ?? text.withValues(alpha: 0.78),
      divider: divider ?? text.withValues(alpha: 0.1),
      buttonBackground: buttonBackground ?? accent,
      buttonText: buttonText ?? Colors.white,
      focusRing: focusRing ?? (dark ? Colors.white : accent),
      fontFamily: fontFamily,
      displayFontFamily: displayFontFamily,
      bodyStyle: bodyStyle,
      displayStyle: displayStyle,
      textScale: textScale,
      size: s,
      fontSize: fontSize ?? s,
      displayFontSize: displayFontSize ?? fontSize ?? s,
      styles: styles,
      cardRadius: cardRadius ?? s(18),
      chipRadius: chipRadius ?? s(40),
      buttonRadius: buttonRadius ?? s(40),
      imageRadius: imageRadius ?? s(14),
      avatarSize: avatarSize ?? s(200),
      sectionSpacing: sectionSpacing ?? s(56),
      cardPadding: cardPadding ?? EdgeInsets.all(s(18)),
      pagePadding: pagePadding,
      gridMaxItemWidth: gridMaxItemWidth ?? s(560),
      gridGap: gridGap ?? s(14),
      contentMaxWidth: contentMaxWidth,
      borderWidth: borderWidth ?? 1,
      focusWidth: focusWidth ?? s(2),
      cardShadow:
          cardShadow ??
          [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.35 : 0.06),
              blurRadius: s(24),
              offset: Offset(0, s(8)),
            ),
          ],
      icons: icons,
      showIcons: showIcons,
      animate: animate,
      animationDuration: animationDuration,
      buttonBuilder: buttonBuilder,
      chipBuilder: chipBuilder,
      imageBuilder: imageBuilder,
      sectionTitleBuilder: sectionTitleBuilder,
      projectCardBuilder: projectCardBuilder,
    );
  }

  /// Every field set: what [PortfolioTheme.new] and [copyWith] build.
  const PortfolioTheme.raw({
    required this.accent,
    required this.accentGradient,
    required this.background,
    required this.surface,
    required this.cardBorder,
    required this.text,
    required this.secondaryText,
    required this.muted,
    required this.link,
    required this.chipBackground,
    required this.chipText,
    required this.divider,
    required this.buttonBackground,
    required this.buttonText,
    required this.focusRing,
    required this.fontFamily,
    required this.displayFontFamily,
    required this.bodyStyle,
    required this.displayStyle,
    required this.textScale,
    required this.size,
    required this.fontSize,
    required this.displayFontSize,
    required this.styles,
    required this.cardRadius,
    required this.chipRadius,
    required this.buttonRadius,
    required this.imageRadius,
    required this.avatarSize,
    required this.sectionSpacing,
    required this.cardPadding,
    required this.pagePadding,
    required this.gridMaxItemWidth,
    required this.gridGap,
    required this.contentMaxWidth,
    required this.borderWidth,
    required this.focusWidth,
    required this.cardShadow,
    required this.icons,
    required this.showIcons,
    required this.animate,
    required this.animationDuration,
    required this.buttonBuilder,
    required this.chipBuilder,
    required this.imageBuilder,
    required this.sectionTitleBuilder,
    required this.projectCardBuilder,
  });

  /// The MyFlix apps' dark look (the site's default): near-black, MyFlix red.
  /// Fonts are left to the app (Bebas Neue and Inter in MyFlix).
  factory PortfolioTheme.myflixDark() => PortfolioTheme(
    accent: const Color(0xFFD43A4F),
    accentGradient: const [Color(0xFFB11226), Color(0xFFD43A4F)],
    background: const Color(0xFF0F0F12),
    surface: const Color(0xFF1A1A1F),
    text: const Color(0xFFFFFFFF),
    cardBorder: const Color(0xFF2A2A30),
    secondaryText: const Color(0xFFB4B4BC),
    muted: const Color(0xFF8A8A93),
    link: const Color(0xFFF07A8A),
    buttonBackground: const Color(0xFFB11226),
  );

  /// The MyFlix apps' light look.
  factory PortfolioTheme.myflixLight() => PortfolioTheme(
    accent: const Color(0xFFB11226),
    accentGradient: const [Color(0xFFB11226), Color(0xFFD43A4F)],
    background: const Color(0xFFF4F4F5),
    surface: const Color(0xFFFFFFFF),
    text: const Color(0xFF111113),
    cardBorder: const Color(0xFFD1D1D6),
    secondaryText: const Color(0xFF52525B),
    muted: const Color(0xFF71717A),
  );

  /// A theme from a Material [ThemeData] (colours and text styles).
  factory PortfolioTheme.fromMaterial(ThemeData theme) {
    final c = theme.colorScheme;
    final t = theme.textTheme;
    return PortfolioTheme(
      accent: c.primary,
      background: c.surface,
      surface: c.surfaceContainerLow,
      text: c.onSurface,
      secondaryText: c.onSurfaceVariant,
      cardBorder: c.outlineVariant,
      divider: c.outlineVariant,
      link: c.primary,
      chipBackground: c.secondaryContainer,
      chipText: c.onSecondaryContainer,
      buttonBackground: c.primary,
      buttonText: c.onPrimary,
      focusRing: c.primary,
      bodyStyle: t.bodyMedium,
      displayStyle: t.headlineMedium,
    );
  }

  // ── Colours ──

  /// Numbers, eyebrows, the accent part of titles, outlined buttons.
  final Color accent;

  /// The hero picture's glow and accent bars.
  final List<Color> accentGradient;

  /// Behind the whole page.
  final Color background;

  /// Cards and tiles.
  final Color surface;
  final Color cardBorder;
  final Color text;

  /// Notes, descriptions, captions.
  final Color secondaryText;

  /// Dates, labels, the quietest text.
  final Color muted;

  /// Text links and outlined buttons' text.
  final Color link;
  final Color chipBackground;
  final Color chipText;
  final Color divider;

  /// Filled (main) buttons.
  final Color buttonBackground;
  final Color buttonText;

  /// The ring around whatever has keyboard or D-pad focus.
  final Color focusRing;

  // ── Text ──

  /// Body text font. Null: the app's default.
  final String? fontFamily;

  /// Titles, names and big numbers. Null: [fontFamily].
  final String? displayFontFamily;

  /// Merged under every body role (e.g. a Google Fonts style).
  final TextStyle? bodyStyle;

  /// Merged under every display role (heroName, sectionTitle, cardTitle,
  /// statNumber, languageName).
  final TextStyle? displayStyle;

  /// Multiplies every font size.
  final double textScale;

  /// A design size (spacing, radii, pictures) in logical pixels.
  final double Function(double designSize) size;

  /// A body font size in logical pixels.
  final double Function(double designSize) fontSize;

  /// A display font size in logical pixels.
  final double Function(double designSize) displayFontSize;

  /// Per-role styles, merged over the defaults: set only what changes, e.g.
  /// `{PortfolioTextRole.sectionTitle: TextStyle(fontSize: 40)}`.
  final Map<PortfolioTextRole, TextStyle> styles;

  // ── Shape and spacing ──

  final double cardRadius;
  final double chipRadius;
  final double buttonRadius;
  final double imageRadius;

  /// The hero photo on a wide window (phones show it at 70%).
  final double avatarSize;

  /// Between sections.
  final double sectionSpacing;
  final EdgeInsetsGeometry cardPadding;

  /// Around the page. Null: a gutter plus the bottom safe area.
  final EdgeInsetsGeometry? pagePadding;

  /// Cards in a grid are at most this wide: wide windows get more columns.
  final double gridMaxItemWidth;
  final double gridGap;

  /// The content column's widest width (logical pixels, not scaled).
  final double contentMaxWidth;
  final double borderWidth;
  final double focusWidth;
  final List<BoxShadow> cardShadow;

  // ── Icons and motion ──

  /// Replaces icons by name: sections (`section.work`, `section.contact`…),
  /// links (`linkedin`, `github`, `whatsapp`, `studio`, `store`,
  /// `certificate`, `code`, `download`, `email`, `phone`, `instapay`,
  /// `paypal`, `website`), and `copy`, `top`, `expand`, `collapse`.
  final Map<String, IconData> icons;

  /// False: buttons and headings without icons.
  final bool showIcons;

  /// False: no expand or scroll animations.
  final bool animate;
  final Duration animationDuration;

  // ── Builders ──

  final PortfolioButtonBuilder? buttonBuilder;
  final PortfolioChipBuilder? chipBuilder;
  final PortfolioImageBuilder? imageBuilder;
  final PortfolioSectionTitleBuilder? sectionTitleBuilder;
  final PortfolioProjectCardBuilder? projectCardBuilder;

  static double _identity(double v) => v;

  /// True on a dark page: dark logos and white tints.
  bool get isDark => background.computeLuminance() < 0.4;

  static const Map<String, IconData> defaultIcons = {
    'section.work': Icons.work_outline_rounded,
    'section.experience': Icons.timeline_rounded,
    'section.studio': Icons.sports_esports_outlined,
    'section.about': Icons.person_outline_rounded,
    'section.toolkit': Icons.handyman_outlined,
    'section.languages': Icons.translate_rounded,
    'section.education': Icons.school_outlined,
    'section.honors': Icons.emoji_events_outlined,
    'section.support': Icons.favorite_outline_rounded,
    'section.contact': Icons.mail_outline_rounded,
    'section': Icons.arrow_downward_rounded,
    'linkedin': Icons.business_center_outlined,
    'github': Icons.code_rounded,
    'whatsapp': Icons.chat_outlined,
    'studio': Icons.sports_esports_outlined,
    'store': Icons.shop_outlined,
    'certificate': Icons.workspace_premium_outlined,
    'code': Icons.inventory_2_outlined,
    'download': Icons.download_rounded,
    'email': Icons.alternate_email_rounded,
    'phone': Icons.call_outlined,
    'instapay': Icons.account_balance_wallet_outlined,
    'paypal': Icons.payments_outlined,
    'website': Icons.open_in_new_rounded,
    'copy': Icons.content_copy_rounded,
    'copied': Icons.check_rounded,
    'top': Icons.arrow_upward_rounded,
    'expand': Icons.add_rounded,
    'collapse': Icons.remove_rounded,
    'logout': Icons.logout_rounded,
    'refresh': Icons.refresh_rounded,
  };

  /// The icon called [name], or null.
  IconData? icon(String name) =>
      showIcons ? icons[name] ?? defaultIcons[name] : null;

  static const _display = {
    PortfolioTextRole.heroName,
    PortfolioTextRole.heroTagline,
    PortfolioTextRole.sectionTitle,
    PortfolioTextRole.cardTitle,
    PortfolioTextRole.statNumber,
    PortfolioTextRole.languageName,
  };

  /// True for roles drawn in [displayFontFamily].
  static bool isDisplay(PortfolioTextRole role) => _display.contains(role);

  /// The text style for [role]: its default, under [bodyStyle] or
  /// [displayStyle], with [styles] merged on top, scaled by [textScale].
  TextStyle style(PortfolioTextRole role, {Color? color}) {
    final (
      double size,
      FontWeight weight,
      Color tone,
      double height,
      double? spacing,
    ) = switch (role) {
      PortfolioTextRole.heroName => (60, FontWeight.w700, text, 0.95, null),
      PortfolioTextRole.heroTagline => (
        60,
        FontWeight.w700,
        accent,
        0.95,
        null,
      ),
      PortfolioTextRole.eyebrow => (
        11.5,
        FontWeight.w600,
        secondaryText,
        1.3,
        1.6,
      ),
      PortfolioTextRole.sectionTitle => (44, FontWeight.w700, text, 1, null),
      PortfolioTextRole.sectionSubtitle => (
        14.5,
        FontWeight.w400,
        secondaryText,
        1.55,
        null,
      ),
      PortfolioTextRole.cardTitle => (28, FontWeight.w700, text, 1.05, null),
      PortfolioTextRole.cardSubtitle => (
        10.5,
        FontWeight.w600,
        muted,
        1.3,
        1.2,
      ),
      PortfolioTextRole.body => (
        14.5,
        FontWeight.w400,
        secondaryText,
        1.6,
        null,
      ),
      PortfolioTextRole.caption => (12, FontWeight.w400, muted, 1.4, null),
      PortfolioTextRole.chip => (11.5, FontWeight.w500, chipText, 1.2, null),
      PortfolioTextRole.button => (13.5, FontWeight.w600, link, 1.2, null),
      PortfolioTextRole.link => (13.5, FontWeight.w600, text, 1.3, null),
      PortfolioTextRole.statNumber => (44, FontWeight.w700, accent, 1, null),
      PortfolioTextRole.statLabel => (12, FontWeight.w400, muted, 1.3, null),
      PortfolioTextRole.date => (11, FontWeight.w600, muted, 1.3, 1.2),
      PortfolioTextRole.languageName => (24, FontWeight.w700, text, 1.1, null),
      PortfolioTextRole.languageLevel => (
        12.5,
        FontWeight.w400,
        secondaryText,
        1.3,
        null,
      ),
      PortfolioTextRole.footer => (11.5, FontWeight.w600, muted, 1.3, 1.2),
    };
    final display = isDisplay(role);
    final base =
        (display ? (displayStyle ?? bodyStyle) : bodyStyle) ??
        const TextStyle();
    final merged = base
        .copyWith(
          fontFamily: display ? displayFontFamily ?? fontFamily : fontFamily,
          fontSize: (display ? displayFontSize : fontSize)(size),
          fontWeight: weight,
          color: color ?? tone,
          height: height,
          letterSpacing: spacing,
        )
        .merge(styles[role]);
    return merged.copyWith(fontSize: (merged.fontSize ?? 14) * textScale);
  }

  PortfolioTheme copyWith({
    Color? accent,
    List<Color>? accentGradient,
    Color? background,
    Color? surface,
    Color? cardBorder,
    Color? text,
    Color? secondaryText,
    Color? muted,
    Color? link,
    Color? chipBackground,
    Color? chipText,
    Color? divider,
    Color? buttonBackground,
    Color? buttonText,
    Color? focusRing,
    String? fontFamily,
    String? displayFontFamily,
    TextStyle? bodyStyle,
    TextStyle? displayStyle,
    double? textScale,
    double Function(double)? size,
    double Function(double)? fontSize,
    double Function(double)? displayFontSize,
    Map<PortfolioTextRole, TextStyle>? styles,
    double? cardRadius,
    double? chipRadius,
    double? buttonRadius,
    double? imageRadius,
    double? avatarSize,
    double? sectionSpacing,
    EdgeInsetsGeometry? cardPadding,
    EdgeInsetsGeometry? pagePadding,
    double? gridMaxItemWidth,
    double? gridGap,
    double? contentMaxWidth,
    double? borderWidth,
    double? focusWidth,
    List<BoxShadow>? cardShadow,
    Map<String, IconData>? icons,
    bool? showIcons,
    bool? animate,
    Duration? animationDuration,
    PortfolioButtonBuilder? buttonBuilder,
    PortfolioChipBuilder? chipBuilder,
    PortfolioImageBuilder? imageBuilder,
    PortfolioSectionTitleBuilder? sectionTitleBuilder,
    PortfolioProjectCardBuilder? projectCardBuilder,
  }) => PortfolioTheme.raw(
    accent: accent ?? this.accent,
    accentGradient: accentGradient ?? this.accentGradient,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    cardBorder: cardBorder ?? this.cardBorder,
    text: text ?? this.text,
    secondaryText: secondaryText ?? this.secondaryText,
    muted: muted ?? this.muted,
    link: link ?? this.link,
    chipBackground: chipBackground ?? this.chipBackground,
    chipText: chipText ?? this.chipText,
    divider: divider ?? this.divider,
    buttonBackground: buttonBackground ?? this.buttonBackground,
    buttonText: buttonText ?? this.buttonText,
    focusRing: focusRing ?? this.focusRing,
    fontFamily: fontFamily ?? this.fontFamily,
    displayFontFamily: displayFontFamily ?? this.displayFontFamily,
    bodyStyle: bodyStyle ?? this.bodyStyle,
    displayStyle: displayStyle ?? this.displayStyle,
    textScale: textScale ?? this.textScale,
    size: size ?? this.size,
    fontSize: fontSize ?? this.fontSize,
    displayFontSize: displayFontSize ?? this.displayFontSize,
    styles: styles ?? this.styles,
    cardRadius: cardRadius ?? this.cardRadius,
    chipRadius: chipRadius ?? this.chipRadius,
    buttonRadius: buttonRadius ?? this.buttonRadius,
    imageRadius: imageRadius ?? this.imageRadius,
    avatarSize: avatarSize ?? this.avatarSize,
    sectionSpacing: sectionSpacing ?? this.sectionSpacing,
    cardPadding: cardPadding ?? this.cardPadding,
    pagePadding: pagePadding ?? this.pagePadding,
    gridMaxItemWidth: gridMaxItemWidth ?? this.gridMaxItemWidth,
    gridGap: gridGap ?? this.gridGap,
    contentMaxWidth: contentMaxWidth ?? this.contentMaxWidth,
    borderWidth: borderWidth ?? this.borderWidth,
    focusWidth: focusWidth ?? this.focusWidth,
    cardShadow: cardShadow ?? this.cardShadow,
    icons: icons ?? this.icons,
    showIcons: showIcons ?? this.showIcons,
    animate: animate ?? this.animate,
    animationDuration: animationDuration ?? this.animationDuration,
    buttonBuilder: buttonBuilder ?? this.buttonBuilder,
    chipBuilder: chipBuilder ?? this.chipBuilder,
    imageBuilder: imageBuilder ?? this.imageBuilder,
    sectionTitleBuilder: sectionTitleBuilder ?? this.sectionTitleBuilder,
    projectCardBuilder: projectCardBuilder ?? this.projectCardBuilder,
  );
}
