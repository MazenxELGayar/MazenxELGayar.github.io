import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../section.dart';
import '../store_support.dart';
import '../data.dart';
import '../loader.dart';
import '../support.dart';
import '../theme.dart';

part 'portfolio_sections.dart';
part 'portfolio_store_support.dart';
part 'portfolio_widgets.dart';

/// Mazen's portfolio as a scrolling page body: everything on
/// mazenxelgayar.github.io, in the same order, under the site's header (brand,
/// section links, language menu, light / dark switch, "Let's talk"), with
/// "back to top" at the end.
///
/// It draws no app bar and no Scaffold: put it inside your own screen.
///
/// - Look: [theme] and [darkTheme] (default: the MyFlix look, light and
///   dark). Pass only [theme] to use that one look always (the switch hides).
/// - Light or dark: [dark] (default: the platform's). The header's switch
///   changes it inside the page and reports it to [onDarkChanged].
/// - Language: [languageCode] (the site's 12, English for the rest, right to
///   left for Arabic). The header's menu changes it inside the page and
///   reports it to [onLanguageChanged].
/// - Apps with their own language and light / dark settings hide both
///   controls: [PortfolioConfig.showLanguagePicker] and
///   [PortfolioConfig.showThemeToggle].
class PortfolioPage extends StatefulWidget {
  const PortfolioPage({
    super.key,
    this.theme,
    this.darkTheme,
    this.dark,
    this.onDarkChanged,
    this.config = const PortfolioConfig(),
    this.languageCode = 'en',
    this.onLanguageChanged,
    this.data,
    this.loader,
    this.scrollController,
  });

  /// The light look, or the only look when [darkTheme] is null.
  final PortfolioTheme? theme;

  /// The dark look.
  final PortfolioTheme? darkTheme;

  /// Start in dark mode. Null: the platform's mode.
  final bool? dark;

  /// The header's light / dark switch was used.
  final ValueChanged<bool>? onDarkChanged;
  final PortfolioConfig config;
  final String languageCode;

  /// The header's language menu was used.
  final ValueChanged<String>? onLanguageChanged;

  /// Shows this content instead of loading it (tests, previews).
  final PortfolioData? data;

  /// Loads the content. Default: a [PortfolioLoader] for [config].
  final PortfolioLoader? loader;

  final ScrollController? scrollController;

  /// The key of each section, to find it in tests: `hero`, `intro`, `projects`,
  /// `experience`, `studio`, `about`, `toolkit`, `languages`, `education`,
  /// `honors`, `support`, `contact`, `footer`, and each custom section's id.
  static ValueKey<String> sectionKey(String name) =>
      ValueKey('portfolio-section-$name');

  /// The key of the header.
  static const headerKey = ValueKey('portfolio-header');

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  PortfolioData? _data;
  StreamSubscription<PortfolioData>? _subscription;
  ScrollController? _ownController;
  final _anchors = <String, GlobalKey>{};
  final _barKey = GlobalKey();
  late String _language = widget.languageCode;
  late bool? _dark = widget.dark;

  ScrollController get _controller =>
      widget.scrollController ?? (_ownController ??= ScrollController());

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PortfolioPage old) {
    super.didUpdateWidget(old);
    if (old.languageCode != widget.languageCode) {
      _language = widget.languageCode;
    }
    if (old.dark != widget.dark) _dark = widget.dark;
    if (old.data != widget.data ||
        old.config.liveUrl != widget.config.liveUrl ||
        old.config.loadLive != widget.config.loadLive) {
      _load();
    }
  }

  void _load() {
    _subscription?.cancel();
    final given = widget.data;
    if (given != null) {
      _data = given;
      return;
    }
    final loader = widget.loader ?? PortfolioLoader(config: widget.config);
    _subscription = loader.load().listen(
      (data) {
        if (mounted) setState(() => _data = data);
      },
      onError: (Object _) {
        // Keep whatever is shown.
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _ownController?.dispose();
    super.dispose();
  }

  GlobalKey _anchor(String name) => _anchors.putIfAbsent(name, GlobalKey.new);

  /// Scrolls to a section (`work`) or a project (`project-packages`).
  void _scrollTo(String anchor) {
    final target = _anchors[anchor]?.currentContext?.findRenderObject();
    if (target == null || !_controller.hasClients) return;
    final viewport = RenderAbstractViewport.maybeOf(target);
    if (viewport == null) return;
    final barHeight =
        (_barKey.currentContext?.findRenderObject() as RenderBox?)
            ?.size
            .height ??
        0;
    final position = _controller.position;
    final offset = (viewport.getOffsetToReveal(target, 0).offset - barHeight)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    final theme = _theme(context);
    if (theme.animate) {
      _controller.animateTo(
        offset,
        duration: theme.animationDuration * 2,
        curve: Curves.easeInOutCubic,
      );
    } else {
      _controller.jumpTo(offset);
    }
  }

  void _open(String url) {
    if (url.startsWith('#')) return _scrollTo(url.substring(1));
    final data = _data;
    final full = data == null || url.contains(':') ? url : data.url(url);
    final open = widget.config.onOpenLink;
    if (open != null) return open(full);
    launchUrl(
      Uri.parse(full),
      mode: LaunchMode.externalApplication,
    ).catchError((Object _) => false);
  }

  /// One look given: it's the only one, and the switch hides.
  bool get _singleTheme => widget.theme != null && widget.darkTheme == null;

  bool _isDark(BuildContext context) =>
      _dark ?? MediaQuery.platformBrightnessOf(context) == Brightness.dark;

  PortfolioTheme _theme(BuildContext context) {
    if (_singleTheme) return widget.theme!;
    return _isDark(context)
        ? widget.darkTheme ?? PortfolioTheme.myflixDark()
        : widget.theme ?? PortfolioTheme.myflixLight();
  }

  void _setDark(bool dark) {
    setState(() => _dark = dark);
    widget.onDarkChanged?.call(dark);
  }

  void _setLanguage(String language) {
    setState(() => _language = language);
    widget.onLanguageChanged?.call(language);
  }

  @override
  Widget build(BuildContext context) {
    final theme = _theme(context);
    final data = _data;
    if (data == null) {
      return ColoredBox(
        color: theme.background,
        child: const SizedBox.expand(),
      );
    }
    final config = widget.config;
    final language = data.languages.contains(_language) ? _language : 'en';
    final hidden = config.hiddenProjects;
    final projects = [
      for (final p in data.projects)
        if (!hidden.contains(p.id)) p,
    ];
    final games = [
      for (final g in data.games)
        if (!hidden.contains(g.id)) g,
    ];
    final support = config.supportMode;
    final showSupport =
        support == PortfolioSupport.links ||
        (support == PortfolioSupport.custom && config.supportBuilder != null);

    // The app's sections in its order (or the site's). Each entry: anchor,
    // widget. Hero brings the intro band, about the toolkit.
    final order = config.resolveSections(data.sectionOrder);
    final overrides = <String, String>{};
    final sections = <(String, Widget)>[];
    final nav = <PortfolioLink>[];
    final siteNav = {
      for (final l in data.nav)
        if (l.isAnchor) l.anchor: l,
    };
    final shownIds = <String>{};
    for (final section in order) {
      if (!shownIds.add(section.anchor)) continue; // listed twice
      final before = sections.length;
      switch (section) {
        case PortfolioCustomSection():
          sections.add((section.anchor, _CustomSection(section)));
          nav.add(
            PortfolioLink(
              text: PortfolioString.literal(section.title),
              url: '#${section.anchor}',
              icon: 'section',
            ),
          );
        case PortfolioBuiltInSection(:final id, :final titleOverride):
          if (titleOverride != null) overrides[id.anchor] = titleOverride;
          switch (id) {
            case PortfolioSectionId.hero:
              sections
                ..add(('top', const _Hero()))
                ..add(('intro', const _IntroStrip()));
            case PortfolioSectionId.projects:
              if (projects.isNotEmpty) {
                sections.add(('work', _Work(projects: projects)));
              }
            case PortfolioSectionId.experience:
              sections.add(('experience', const _Experience()));
            case PortfolioSectionId.studio:
              sections.add(('studio', _Studio(games: games)));
            case PortfolioSectionId.about:
              sections
                ..add(('about', const _About()))
                ..add(('toolkit', const _Toolkit()));
            case PortfolioSectionId.languages:
              sections.add(('languages', const _Languages()));
            case PortfolioSectionId.education:
              sections.add(('education', const _Education()));
            case PortfolioSectionId.honors:
              sections.add(('honors', const _Honors()));
            case PortfolioSectionId.support:
              if (showSupport) {
                sections.add(('support', _Support(mode: support)));
              }
            case PortfolioSectionId.contact:
              sections.add(('contact', const _Contact()));
          }
          // The header links the site's menu has, and renamed sections.
          final link = siteNav[id.anchor];
          if (sections.length > before &&
              id != PortfolioSectionId.hero &&
              (link != null || titleOverride != null)) {
            nav.add(
              PortfolioLink(
                text: titleOverride != null
                    ? PortfolioString.literal(titleOverride)
                    : link!.text,
                url: '#${id.anchor}',
                icon: 'section',
              ),
            );
          }
      }
    }
    sections.add(('footer', const _Footer()));
    // The full-screen support style scrolls on to whatever comes next.
    final supportAt = sections.indexWhere((e) => e.$1 == 'support');
    if (supportAt >= 0 &&
        config.supportStyle == PortfolioSupportStyle.fullScreen) {
      sections[supportAt] = (
        'support',
        _SupportScreen(mode: support, next: sections[supportAt + 1].$1),
      );
    }

    return Directionality(
      textDirection: data.rtl.contains(language)
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: ColoredBox(
        color: theme.background,
        child: LayoutBuilder(
          builder: (context, box) => _Scope(
            theme: theme,
            data: data,
            language: language,
            config: config,
            open: _open,
            wide: box.maxWidth >= 760,
            anchor: _anchor,
            height: box.maxHeight.isFinite ? box.maxHeight : 0,
            headerHeight: config.showHeader ? theme.size(68) : 0,
            titleOverrides: overrides,
            child: FocusTraversalGroup(
              child: CustomScrollView(
                controller: _controller,
                slivers: [
                  if (config.showHeader)
                    SliverPersistentHeader(
                      pinned: !config.hideHeaderOnScroll,
                      floating: config.hideHeaderOnScroll,
                      delegate: _BarDelegate(
                        height: theme.size(68),
                        child: _Header(
                          key: PortfolioPage.headerKey,
                          barKey: _barKey,
                          nav: config.showMenu ? nav : const [],
                          showLogo: config.headerLogo,
                          onBack: config.onBack,
                          onLanguage: config.showLanguagePicker
                              ? _setLanguage
                              : null,
                          onDark: config.showThemeToggle && !_singleTheme
                              ? _setDark
                              : null,
                        ),
                      ),
                    ),
                  // Built all at once (one page of content), so the header
                  // and `#` links can reach any section.
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (name, child) in sections)
                          KeyedSubtree(
                            key: PortfolioPage.sectionKey(switch (name) {
                              'top' => 'hero',
                              'work' => 'projects',
                              _ => name,
                            }),
                            child: Container(key: _anchor(name), child: child),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reads the portfolio's text inside a builder ([PortfolioTheme]'s
/// `projectCardBuilder` and friends).
abstract final class PortfolioText {
  /// [text] in the page's language.
  static String of(BuildContext context, PortfolioString? text) =>
      _plain(_Scope.of(context).tr(text));
}

class _BarDelegate extends SliverPersistentHeaderDelegate {
  _BarDelegate({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      SizedBox.expand(child: child);

  @override
  bool shouldRebuild(_BarDelegate old) =>
      old.height != height || old.child != child;
}
