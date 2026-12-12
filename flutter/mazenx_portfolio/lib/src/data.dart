import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Alignment;

import 'section.dart';

// The portfolio's content, as published by the site in portfolio.json (see
// tools/build-portfolio-json.mjs in the site repository for the format).
// Parsing never throws on a missing optional field: an older or newer file
// still shows what it can.

/// A text: a translation key, or the same literal in every language.
@immutable
class PortfolioString {
  const PortfolioString.key(String this.key) : literal = null;
  const PortfolioString.literal(String this.literal) : key = null;

  final String? key;
  final String? literal;

  static PortfolioString? parse(Object? json) {
    if (json is String) return PortfolioString.literal(json);
    if (json is! Map) return null;
    final k = json['k'];
    if (k is String) return PortfolioString.key(k);
    final t = json['t'];
    if (t is String) return PortfolioString.literal(t);
    return null;
  }

  @override
  String toString() => key ?? literal ?? '';
}

/// A picture on the site, with what to do in dark mode.
@immutable
class PortfolioImage {
  const PortfolioImage({
    required this.src,
    this.srcDark,
    this.darkTint,
    this.lightTint,
    this.alt,
    this.align,
  });

  /// Path relative to [PortfolioData.baseUrl].
  final String src;

  /// Replaces [src] on a dark page.
  final String? srcDark;

  /// Draws the picture in one colour on a dark page: `white`.
  final String? darkTint;

  /// Draws the picture in one colour on a light page: `ink` (the text colour).
  final String? lightTint;

  /// Describes the picture (English).
  final String? alt;

  /// Which part stays in view when the picture is cropped to fill a box:
  /// `top`, `bottom`, `left`, `right`, `top-left`, `top-right`, `bottom-left`,
  /// `bottom-right` or `center`. Null when the JSON doesn't say.
  final String? align;

  /// [align] as an [Alignment]; [Alignment.center] when missing or unknown.
  Alignment get alignment => alignmentOf(align) ?? Alignment.center;

  /// The [Alignment] for an `align` value, or null for a missing or unknown one.
  static Alignment? alignmentOf(String? align) => switch (align) {
    'top' => Alignment.topCenter,
    'bottom' => Alignment.bottomCenter,
    'left' => Alignment.centerLeft,
    'right' => Alignment.centerRight,
    'top-left' => Alignment.topLeft,
    'top-right' => Alignment.topRight,
    'bottom-left' => Alignment.bottomLeft,
    'bottom-right' => Alignment.bottomRight,
    'center' => Alignment.center,
    _ => null,
  };

  static PortfolioImage? parse(Object? json) {
    if (json is! Map || json['src'] is! String) return null;
    return PortfolioImage(
      src: json['src'] as String,
      srcDark: json['srcDark'] as String?,
      darkTint: json['darkTint'] as String?,
      lightTint: json['lightTint'] as String?,
      alt: json['alt'] as String?,
      align: json['align'] is String ? json['align'] as String : null,
    );
  }

  /// The path to show on a light or dark page.
  String pathFor({required bool dark}) => dark ? (srcDark ?? src) : src;

  /// The bundled copy of [path]: the same file name, as webp.
  static String bundledName(String path) {
    final name = path.split('/').last;
    final dot = name.lastIndexOf('.');
    return '${dot < 0 ? name : name.substring(0, dot)}.webp';
  }
}

/// A button or link: a web page, a store, a file, `mailto:`, `tel:`, or a
/// place on the page (`#work`, `#project-packages`).
@immutable
class PortfolioLink {
  const PortfolioLink({
    required this.text,
    required this.url,
    this.icon = 'website',
    this.caption,
  });

  final PortfolioString text;
  final String url;

  /// What it opens: linkedin, github, whatsapp, studio, store, certificate,
  /// code, download, email, phone, instapay, paypal, section, website.
  final String icon;

  /// A small line above the text (support links).
  final PortfolioString? caption;

  /// Points at a section or project on this page.
  bool get isAnchor => url.startsWith('#');

  /// The anchor without `#`: `work`, `project-packages`.
  String get anchor => url.substring(1);

  static PortfolioLink? parse(Object? json) {
    if (json is! Map || json['url'] is! String) return null;
    final text = PortfolioString.parse(json['text']);
    if (text == null) return null;
    return PortfolioLink(
      text: text,
      url: json['url'] as String,
      icon: json['icon'] as String? ?? 'website',
      caption: PortfolioString.parse(json['caption']),
    );
  }
}

/// A number with its label: "7 apps".
@immutable
class PortfolioFact {
  const PortfolioFact(this.value, this.label);

  final PortfolioString value;
  final PortfolioString label;

  static PortfolioFact? parse(Object? json) {
    if (json is! Map) return null;
    final value = PortfolioString.parse(json['value']);
    final label = PortfolioString.parse(json['label']);
    return value == null || label == null ? null : PortfolioFact(value, label);
  }
}

/// An app of a project, shown as a small tile.
@immutable
class PortfolioApp {
  const PortfolioApp({
    required this.image,
    required this.name,
    this.caption,
    this.fills = false,
  });

  final PortfolioImage image;
  final String name;

  /// The logo is a picture with its own background (Penguin Staff's orange
  /// square): it fills the tile edge to edge instead of sitting on it.
  final bool fills;

  /// A small badge on the tile ("Web").
  final PortfolioString? caption;

  static PortfolioApp? parse(Object? json) {
    if (json is! Map) return null;
    final image = PortfolioImage.parse(json['image']);
    if (image == null) return null;
    return PortfolioApp(
      image: image,
      name: json['name'] as String? ?? '',
      caption: PortfolioString.parse(json['caption']),
      fills: json['fills'] == true,
    );
  }
}

/// A project or a game.
@immutable
class PortfolioProject {
  const PortfolioProject({
    required this.id,
    required this.image,
    required this.cover,
    required this.label,
    required this.topline,
    required this.side,
    required this.title,
    required this.summary,
    required this.facts,
    required this.long,
    required this.tags,
    required this.apps,
    required this.links,
    required this.contribution,
  });

  /// Hides it with [PortfolioConfig.hiddenProjects]; `#project-<id>` links
  /// scroll to it.
  final String id;
  final PortfolioImage? image;

  /// The picture fills its box (a game cover) instead of sitting whole on a
  /// backdrop (a logo).
  final bool cover;

  /// The small label on the picture.
  final PortfolioString? label;
  final PortfolioString? topline;

  /// Right of the topline: "PART-TIME · EGYPT".
  final List<PortfolioString> side;
  final PortfolioString title;
  final PortfolioString? summary;
  final List<PortfolioFact> facts;

  /// The full story, under "See more".
  final PortfolioString? long;

  /// Platforms and skills (not translated).
  final List<String> tags;
  final List<PortfolioApp> apps;
  final List<PortfolioLink> links;

  /// "My contribution".
  final PortfolioString? contribution;

  static PortfolioProject? parse(Object? json) {
    if (json is! Map) return null;
    final title = PortfolioString.parse(json['title']);
    if (title == null) return null;
    final visual = json['visual'] is Map ? json['visual'] as Map : const {};
    return PortfolioProject(
      id: json['id'] as String? ?? '',
      image: PortfolioImage.parse(visual['image']),
      cover: visual['cover'] == true,
      label: PortfolioString.parse(visual['label']),
      topline: PortfolioString.parse(json['topline']),
      side: _list(json['side'], PortfolioString.parse),
      title: title,
      summary: PortfolioString.parse(json['summary']),
      facts: _list(json['facts'], PortfolioFact.parse),
      long: PortfolioString.parse(json['long']),
      tags: _list(json['tags'], (t) => t is String ? t : null),
      apps: _list(json['apps'], PortfolioApp.parse),
      links: _list(json['links'], PortfolioLink.parse),
      contribution: PortfolioString.parse(json['contribution']),
    );
  }
}

/// A job on the experience timeline.
@immutable
class PortfolioJob {
  const PortfolioJob({
    required this.logo,
    required this.url,
    required this.logoFills,
    required this.role,
    required this.description,
    required this.meta,
  });

  final PortfolioImage? logo;
  final String? url;

  /// The logo is a picture with its own background: it fills the tile.
  final bool logoFills;

  /// "Senior Flutter Developer · Penguin".
  final PortfolioString role;
  final PortfolioString? description;

  /// Country, type, dates.
  final List<PortfolioString> meta;

  static PortfolioJob? parse(Object? json) {
    if (json is! Map) return null;
    final role = PortfolioString.parse(json['role']);
    if (role == null) return null;
    return PortfolioJob(
      logo: PortfolioImage.parse(json['logo']),
      url: json['url'] as String?,
      logoFills: json['logoFills'] == true,
      role: role,
      description: PortfolioString.parse(json['description']),
      meta: _list(json['meta'], PortfolioString.parse),
    );
  }
}

/// A group of tools in the toolkit.
@immutable
class PortfolioToolGroup {
  const PortfolioToolGroup({
    required this.number,
    required this.title,
    required this.tools,
  });

  final PortfolioString? number;
  final PortfolioString title;
  final List<String> tools;
}

/// A spoken language.
@immutable
class PortfolioLanguage {
  const PortfolioLanguage(this.name, this.level);

  final PortfolioString name;
  final PortfolioString level;
}

/// A degree or a course.
@immutable
class PortfolioSchool {
  const PortfolioSchool({
    required this.logo,
    required this.title,
    required this.lines,
    required this.link,
  });

  final PortfolioImage? logo;
  final PortfolioString title;
  final List<PortfolioString> lines;
  final PortfolioLink? link;
}

/// A photo in the honors gallery.
@immutable
class PortfolioPhoto {
  const PortfolioPhoto(this.image, {this.wide = false});

  final PortfolioImage image;

  /// Shown across the gallery's full width.
  final bool wide;
}

/// A section's small line, title and note.
@immutable
class PortfolioHeading {
  const PortfolioHeading({this.eyebrow, required this.title, this.note});

  final PortfolioString? eyebrow;

  /// May hold `<em>…</em>` around its accent part.
  final PortfolioString title;
  final PortfolioString? note;

  static PortfolioHeading parse(Object? json) {
    final map = json is Map ? json : const {};
    return PortfolioHeading(
      eyebrow: PortfolioString.parse(map['eyebrow']),
      title:
          PortfolioString.parse(map['title']) ??
          const PortfolioString.literal(''),
      note: PortfolioString.parse(map['note']),
    );
  }
}

/// Everything the portfolio shows, and its text in every language.
@immutable
class PortfolioData {
  const PortfolioData._(this._json, this.strings, this.rtl, this.baseUrl);

  /// Reads portfolio.json. Throws [FormatException] when it isn't one.
  factory PortfolioData.parse(String source) {
    final json = jsonDecode(source);
    if (json is! Map<String, Object?> ||
        json['content'] is! Map ||
        json['strings'] is! Map ||
        (json['strings'] as Map)['en'] is! Map) {
      throw const FormatException('Not a portfolio.json');
    }
    final strings = <String, Map<String, String>>{
      for (final e in (json['strings'] as Map).entries)
        if (e.value is Map)
          e.key as String: {
            for (final s in (e.value as Map).entries)
              if (s.value is String) s.key as String: s.value as String,
          },
    };
    return PortfolioData._(json['content'] as Map<String, Object?>, strings, {
      ..._list(json['rtl'], (v) => v is String ? v : null),
    }, json['baseUrl'] as String? ?? 'https://mazenxelgayar.github.io/');
  }

  final Map<String, Object?> _json;

  /// Language code → key → text.
  final Map<String, Map<String, String>> strings;

  /// Languages written right to left.
  final Set<String> rtl;

  /// Where image and file paths start.
  final String baseUrl;

  /// The languages the portfolio is written in.
  Iterable<String> get languages => strings.keys;

  /// [s] in [language], falling back to English, then to the key.
  String text(PortfolioString? s, String language) {
    if (s == null) return '';
    final literal = s.literal;
    if (literal != null) return literal;
    final key = s.key!;
    return strings[language]?[key] ?? strings['en']?[key] ?? key;
  }

  /// [path] as a full address.
  String url(String path) => Uri.parse(baseUrl).resolve(path).toString();

  Map<String, Object?> _map(String key) => _json[key] is Map
      ? (_json[key] as Map).cast<String, Object?>()
      : const {};

  // ── Brand and navigation ──

  PortfolioImage? get brandLogo => PortfolioImage.parse(_map('brand')['logo']);
  PortfolioString? get brandName =>
      PortfolioString.parse(_map('brand')['name']);

  /// The site's section order (its `<section>`s in index.html), or null when
  /// this portfolio.json has none.
  List<PortfolioSectionId>? get sectionOrder {
    final raw = _json['sectionOrder'];
    if (raw is! List) return null;
    final ids = <PortfolioSectionId>[];
    for (final v in raw) {
      final id = v is String ? PortfolioSectionId.parse(v) : null;
      if (id != null && !ids.contains(id)) ids.add(id);
    }
    return ids.isEmpty ? null : ids;
  }

  /// Each language's own name ("العربية"), by code.
  Map<String, String> get languageNames => {
    for (final e in _map('languageNames').entries)
      if (e.value is String) e.key: e.value as String,
  };

  /// The light / dark switch's labels ("Dark mode").
  PortfolioString? get darkModeLabel =>
      PortfolioString.parse(_map('theme')['dark']);
  PortfolioString? get lightModeLabel =>
      PortfolioString.parse(_map('theme')['light']);

  /// The site's menu: links to sections (`#work`, `#contact`…).
  List<PortfolioLink> get nav => _list(_json['nav'], PortfolioLink.parse);

  // ── Hero ──

  PortfolioString? get openToWork =>
      PortfolioString.parse(_map('hero')['openToWork']);
  PortfolioString? get heroEyebrow =>
      PortfolioString.parse(_map('hero')['eyebrow']);
  PortfolioString? get heroTitle =>
      PortfolioString.parse(_map('hero')['title']);
  PortfolioString? get heroLede => PortfolioString.parse(_map('hero')['lede']);

  /// Explore work, download CV, email, phone.
  List<PortfolioLink> get heroActions =>
      _list(_map('hero')['actions'], PortfolioLink.parse);
  PortfolioString? get heroMeta => PortfolioString.parse(_map('hero')['meta']);

  /// LinkedIn, GitHub, WhatsApp, MazenX Studio, pub.dev.
  List<PortfolioLink> get heroLinks =>
      _list(_map('hero')['links'], PortfolioLink.parse);
  PortfolioImage? get photo => PortfolioImage.parse(_map('hero')['photo']);
  PortfolioString? get orbitCaption =>
      PortfolioString.parse(_map('hero')['orbitCaption']);
  List<PortfolioString> get orbitTags =>
      _list(_map('hero')['orbitTags'], PortfolioString.parse);

  /// The strip under the hero: "PRODUCT ENGINEERING"…
  List<PortfolioString> get intro =>
      _list(_json['intro'], PortfolioString.parse);

  // ── Sections ──

  PortfolioHeading get workHeading => PortfolioHeading.parse(_map('work'));
  List<PortfolioProject> get projects =>
      _list(_map('work')['projects'], PortfolioProject.parse);

  PortfolioHeading get experienceHeading =>
      PortfolioHeading.parse(_map('experience'));
  List<PortfolioJob> get jobs =>
      _list(_map('experience')['jobs'], PortfolioJob.parse);

  PortfolioImage? get studioCover =>
      PortfolioImage.parse(_map('studio')['cover']);
  PortfolioHeading get studioHeading => PortfolioHeading.parse(_map('studio'));
  PortfolioLink? get studioLink => PortfolioLink.parse(_map('studio')['link']);
  List<PortfolioProject> get games =>
      _list(_map('studio')['games'], PortfolioProject.parse);

  PortfolioHeading get aboutHeading => PortfolioHeading.parse(_map('about'));
  PortfolioString? get aboutLede =>
      PortfolioString.parse(_map('about')['lede']);
  PortfolioString? get aboutBody =>
      PortfolioString.parse(_map('about')['body']);
  List<PortfolioFact> get stats =>
      _list(_map('about')['stats'], PortfolioFact.parse);

  PortfolioHeading get toolkitHeading =>
      PortfolioHeading.parse(_map('toolkit'));
  List<PortfolioToolGroup> get toolGroups =>
      _list(_map('toolkit')['groups'], (g) {
        if (g is! Map) return null;
        final title = PortfolioString.parse(g['title']);
        if (title == null) return null;
        return PortfolioToolGroup(
          number: PortfolioString.parse(g['number']),
          title: title,
          tools: _list(g['tools'], (t) => t is String ? t : null),
        );
      });

  /// The languages' eyebrow and title (their note is [languagesNote], under
  /// the cards).
  PortfolioHeading get languagesHeading {
    final heading = PortfolioHeading.parse(_map('languages'));
    return PortfolioHeading(eyebrow: heading.eyebrow, title: heading.title);
  }

  List<PortfolioLanguage> get spokenLanguages =>
      _list(_map('languages')['items'], (l) {
        if (l is! Map) return null;
        final name = PortfolioString.parse(l['name']);
        final level = PortfolioString.parse(l['level']);
        return name == null || level == null
            ? null
            : PortfolioLanguage(name, level);
      });
  PortfolioString? get languagesNote =>
      PortfolioString.parse(_map('languages')['note']);

  PortfolioHeading get educationHeading =>
      PortfolioHeading.parse(_map('education'));
  PortfolioImage? get educationPhoto =>
      PortfolioImage.parse(_map('education')['photo']);
  List<PortfolioSchool> get schools => _list(_map('education')['schools'], (s) {
    if (s is! Map) return null;
    final title = PortfolioString.parse(s['title']);
    if (title == null) return null;
    return PortfolioSchool(
      logo: PortfolioImage.parse(s['logo']),
      title: title,
      lines: _list(s['lines'], PortfolioString.parse),
      link: PortfolioLink.parse(s['link']),
    );
  });

  PortfolioHeading get honorsHeading => PortfolioHeading.parse(_map('honors'));
  PortfolioString? get honorsSubtitle =>
      PortfolioString.parse(_map('honors')['subtitle']);
  List<PortfolioString> get honors =>
      _list(_map('honors')['items'], PortfolioString.parse);
  PortfolioString? get certificatesTitle =>
      PortfolioString.parse(_map('honors')['certificatesTitle']);
  List<PortfolioLink> get certificates =>
      _list(_map('honors')['certificates'], PortfolioLink.parse);
  List<PortfolioPhoto> get honorPhotos => _list(_map('honors')['photos'], (p) {
    final image = PortfolioImage.parse(p);
    return image == null
        ? null
        : PortfolioPhoto(image, wide: (p as Map)['wide'] == true);
  });

  PortfolioHeading get supportHeading =>
      PortfolioHeading.parse(_map('support'));
  List<PortfolioLink> get supportLinks =>
      _list(_map('support')['links'], PortfolioLink.parse);

  PortfolioHeading get contactHeading =>
      PortfolioHeading.parse(_map('contact'));
  PortfolioString? get contactOpenToWork =>
      PortfolioString.parse(_map('contact')['openToWork']);
  String get email => _map('contact')['email'] as String? ?? '';
  String get emailSubject => _map('contact')['emailSubject'] as String? ?? '';
  String get phone => _map('contact')['phone'] as String? ?? '';
  String get phoneLabel => _map('contact')['phoneLabel'] as String? ?? phone;
  PortfolioString? get copyEmail =>
      PortfolioString.parse(_map('contact')['copyEmail']);

  /// Download CV, WhatsApp, LinkedIn, GitHub, MazenX Studio, pub.dev.
  List<PortfolioLink> get contactLinks =>
      _list(_map('contact')['links'], PortfolioLink.parse);

  PortfolioString? get footerTagline =>
      PortfolioString.parse(_map('footer')['tagline']);
  PortfolioString? get backToTop =>
      PortfolioString.parse(_map('footer')['backToTop']);

  /// `mailto:` with the subject.
  String get mailto =>
      'mailto:$email?subject=${Uri.encodeComponent(emailSubject)}';
}

List<T> _list<T>(Object? json, T? Function(Object?) parse) => [
  if (json is List)
    for (final item in json) ?parse(item),
];
