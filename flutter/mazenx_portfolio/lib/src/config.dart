import 'package:flutter/widgets.dart';

import 'section.dart';
import 'support.dart';

/// Reads the cached portfolio JSON (null when there is none).
typedef PortfolioCacheRead = Future<String?> Function();

/// Saves the portfolio JSON fetched from the site.
typedef PortfolioCacheWrite = Future<void> Function(String json);

/// What the portfolio shows and where it loads from.
///
/// The sections belong to the app: the live content can change the text, the
/// projects, the links and (for apps on the default order) the order, but
/// never shows a section the app left out.
///
/// ```dart
/// PortfolioConfig.defaults()                        // the site's order
///     .without({PortfolioSectionId.studio})         // hide
///     .moveBefore(PortfolioSectionId.contact, PortfolioSectionId.projects)
///     .insertAfter(PortfolioSectionId.projects, PortfolioSection.custom(...));
/// ```
@immutable
class PortfolioConfig {
  const PortfolioConfig({
    this.sections,
    this.showHeader = true,
    this.showLanguagePicker = true,
    this.showThemeToggle = true,
    this.showLogo,
    this.showMenu = true,
    this.hideHeaderOnScroll = false,
    this.onBack,
    this.support,
    this.supportStyle = PortfolioSupportStyle.section,
    this.supportBuilder,
    this.hiddenProjects = const {},
    this.readCache,
    this.writeCache,
    this.liveUrl = defaultLiveUrl,
    this.loadLive = true,
    this.networkImages = true,
    this.onOpenLink,
  }) : sectionEdits = const [];

  /// The site's sections in the site's order (which the live portfolio.json
  /// may change). Same as `PortfolioConfig()`.
  const PortfolioConfig.defaults({
    this.showHeader = true,
    this.showLanguagePicker = true,
    this.showThemeToggle = true,
    this.showLogo,
    this.showMenu = true,
    this.hideHeaderOnScroll = false,
    this.onBack,
    this.support,
    this.supportStyle = PortfolioSupportStyle.section,
    this.supportBuilder,
    this.hiddenProjects = const {},
    this.readCache,
    this.writeCache,
    this.liveUrl = defaultLiveUrl,
    this.loadLive = true,
    this.networkImages = true,
    this.onOpenLink,
  }) : sections = null,
       sectionEdits = const [];

  const PortfolioConfig._({
    required this.sections,
    required this.sectionEdits,
    required this.showHeader,
    required this.showLanguagePicker,
    required this.showThemeToggle,
    required this.showLogo,
    required this.showMenu,
    required this.hideHeaderOnScroll,
    required this.onBack,
    required this.support,
    required this.supportStyle,
    required this.supportBuilder,
    required this.hiddenProjects,
    required this.readCache,
    required this.writeCache,
    required this.liveUrl,
    required this.loadLive,
    required this.networkImages,
    required this.onOpenLink,
  });

  /// Where the site publishes the portfolio.
  static const defaultLiveUrl =
      'https://mazenxelgayar.github.io/portfolio.json';

  /// The sections, in display order; a section left out is hidden. Null:
  /// the site's order ([defaultPortfolioSections], or the order the live
  /// portfolio.json carries), changed by [sectionEdits].
  ///
  /// An explicit list always wins over the site's order.
  final List<PortfolioSection>? sections;

  /// The helpers' changes ([without], [moveBefore], [insertAfter]…) to the
  /// site's order, when [sections] is null.
  final List<PortfolioSectionEdit> sectionEdits;

  /// The site's header pinned at the top: brand, section links, language
  /// menu, light / dark switch, "Let's talk".
  final bool showHeader;

  /// The header's language menu. Turn it off when the app has its own
  /// language setting and passes it as `PortfolioPage.languageCode`.
  final bool showLanguagePicker;

  /// The header's light / dark switch. Turn it off when the app has its own
  /// and passes its look as `PortfolioPage.theme`.
  final bool showThemeToggle;

  /// The header's MazenX logo (and name on wide windows), which scrolls to
  /// the top. Null: shown unless the header has a back arrow ([onBack]), as
  /// in an app's own page.
  final bool? showLogo;

  /// Whether the header shows the logo ([showLogo], or its default).
  bool get headerLogo => showLogo ?? onBack == null;

  /// The header's section links (a menu on narrow windows) and "Let's talk".
  final bool showMenu;

  /// Slide the header away while scrolling down and back when scrolling up,
  /// instead of keeping it pinned.
  final bool hideHeaderOnScroll;

  /// A back arrow at the start of the header (an app's own page): null, no
  /// arrow.
  final VoidCallback? onBack;

  /// The tip section. Null: [PortfolioSupport.forPlatform] without store
  /// billing (links on the web and desktop, hidden on Android and iOS).
  final PortfolioSupport? support;

  /// The support section's layout: a section like the others, or the whole
  /// first screen with a "See my work" button.
  final PortfolioSupportStyle supportStyle;

  /// The widget the [PortfolioSupport.custom] mode shows under the support
  /// note (the app's own store tip buttons). Without it, custom shows
  /// nothing.
  final WidgetBuilder? supportBuilder;

  /// Ids of projects or games to leave out (`id` in portfolio.json), e.g.
  /// `{'myflix'}` inside MyFlix itself.
  final Set<String> hiddenProjects;

  /// Reads the last portfolio JSON fetched from the site. Without it every
  /// start shows the bundled copy until the live one arrives.
  final PortfolioCacheRead? readCache;

  /// Saves the portfolio JSON fetched from the site, for [readCache].
  final PortfolioCacheWrite? writeCache;

  /// The live portfolio JSON.
  final String liveUrl;

  /// False: show the cached or bundled copy only, never fetch.
  final bool loadLive;

  /// False: show only the bundled images, never fetch them from the site.
  final bool networkImages;

  /// Opens a link (web page, store, file, `mailto:`, `tel:`). Defaults to
  /// url_launcher, outside the app.
  final void Function(String url)? onOpenLink;

  /// The support mode in effect.
  PortfolioSupport get supportMode =>
      support ?? PortfolioSupport.forPlatform(hasStoreBilling: false);

  /// The sections to show, in order, given the site's order ([siteOrder],
  /// from portfolio.json; null: [defaultPortfolioSections]). Built-in
  /// sections the site's order leaves out keep their place at the end.
  List<PortfolioSection> resolveSections([
    List<PortfolioSectionId>? siteOrder,
  ]) {
    final explicit = sections;
    if (explicit != null) return explicit;
    var list = <PortfolioSection>[
      if (siteOrder != null) ...[
        for (final id in siteOrder) PortfolioSection.builtIn(id),
        for (final id in PortfolioSectionId.values)
          if (!siteOrder.contains(id)) PortfolioSection.builtIn(id),
      ] else
        ...defaultPortfolioSections,
    ];
    for (final edit in sectionEdits) {
      list = edit(list);
    }
    return list;
  }

  PortfolioConfig _edit(PortfolioSectionEdit edit) {
    final explicit = sections;
    return explicit != null
        ? _copy(sections: edit(explicit))
        : _copy(sectionEdits: [...sectionEdits, edit]);
  }

  /// Hides these sections ([PortfolioSectionId]s or custom ids).
  PortfolioConfig without(Set<Object> ids) =>
      _edit(PortfolioSectionEdits.without(ids));

  /// Moves section [id] just before [before].
  PortfolioConfig moveBefore(Object id, Object before) =>
      _edit(PortfolioSectionEdits.moveBefore(id, before));

  /// Moves section [id] just after [after].
  PortfolioConfig moveAfter(Object id, Object after) =>
      _edit(PortfolioSectionEdits.moveAfter(id, after));

  /// Adds [section] just after [after] (at the end when it isn't shown).
  PortfolioConfig insertAfter(Object after, PortfolioSection section) =>
      _edit(PortfolioSectionEdits.insertAfter(after, section));

  /// Adds [section] just before [before] (at the end when it isn't shown).
  PortfolioConfig insertBefore(Object before, PortfolioSection section) =>
      _edit(PortfolioSectionEdits.insertBefore(before, section));

  /// Puts [section] in the place of [id] (e.g. a built-in section with a
  /// `titleOverride`).
  PortfolioConfig replace(Object id, PortfolioSection section) =>
      _edit(PortfolioSectionEdits.replace(id, section));

  PortfolioConfig _copy({
    List<PortfolioSection>? sections,
    List<PortfolioSectionEdit>? sectionEdits,
    bool? showHeader,
    bool? showLanguagePicker,
    bool? showThemeToggle,
    bool? showLogo,
    bool? showMenu,
    bool? hideHeaderOnScroll,
    VoidCallback? onBack,
    PortfolioSupport? support,
    PortfolioSupportStyle? supportStyle,
    WidgetBuilder? supportBuilder,
    Set<String>? hiddenProjects,
    PortfolioCacheRead? readCache,
    PortfolioCacheWrite? writeCache,
    String? liveUrl,
    bool? loadLive,
    bool? networkImages,
    void Function(String url)? onOpenLink,
  }) => PortfolioConfig._(
    sections: sections ?? this.sections,
    sectionEdits: sectionEdits ?? this.sectionEdits,
    showHeader: showHeader ?? this.showHeader,
    showLanguagePicker: showLanguagePicker ?? this.showLanguagePicker,
    showThemeToggle: showThemeToggle ?? this.showThemeToggle,
    showLogo: showLogo ?? this.showLogo,
    showMenu: showMenu ?? this.showMenu,
    hideHeaderOnScroll: hideHeaderOnScroll ?? this.hideHeaderOnScroll,
    onBack: onBack ?? this.onBack,
    support: support ?? this.support,
    supportStyle: supportStyle ?? this.supportStyle,
    supportBuilder: supportBuilder ?? this.supportBuilder,
    hiddenProjects: hiddenProjects ?? this.hiddenProjects,
    readCache: readCache ?? this.readCache,
    writeCache: writeCache ?? this.writeCache,
    liveUrl: liveUrl ?? this.liveUrl,
    loadLive: loadLive ?? this.loadLive,
    networkImages: networkImages ?? this.networkImages,
    onOpenLink: onOpenLink ?? this.onOpenLink,
  );

  /// A copy with these fields changed. [sections] set here replaces the
  /// helpers' edits.
  PortfolioConfig copyWith({
    List<PortfolioSection>? sections,
    bool? showHeader,
    bool? showLanguagePicker,
    bool? showThemeToggle,
    bool? showLogo,
    bool? showMenu,
    bool? hideHeaderOnScroll,
    VoidCallback? onBack,
    PortfolioSupport? support,
    PortfolioSupportStyle? supportStyle,
    WidgetBuilder? supportBuilder,
    Set<String>? hiddenProjects,
    PortfolioCacheRead? readCache,
    PortfolioCacheWrite? writeCache,
    String? liveUrl,
    bool? loadLive,
    bool? networkImages,
    void Function(String url)? onOpenLink,
  }) => _copy(
    sections: sections,
    sectionEdits: sections != null ? const [] : null,
    showHeader: showHeader,
    showLanguagePicker: showLanguagePicker,
    showThemeToggle: showThemeToggle,
    showLogo: showLogo,
    showMenu: showMenu,
    hideHeaderOnScroll: hideHeaderOnScroll,
    onBack: onBack,
    support: support,
    supportStyle: supportStyle,
    supportBuilder: supportBuilder,
    hiddenProjects: hiddenProjects,
    readCache: readCache,
    writeCache: writeCache,
    liveUrl: liveUrl,
    loadLive: loadLive,
    networkImages: networkImages,
    onOpenLink: onOpenLink,
  );
}
