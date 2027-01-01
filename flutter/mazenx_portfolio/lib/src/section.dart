import 'package:flutter/widgets.dart';

import 'theme.dart';

/// The portfolio's own sections, in the website's order.
enum PortfolioSectionId {
  /// The photo, name, intro and quick links at the top (with the intro band).
  hero,

  /// Selected work: the project cards.
  projects,
  experience,

  /// MazenX Studio and its games.
  studio,

  /// How I work, the numbers and the toolkit.
  about,

  /// Spoken languages.
  languages,
  education,

  /// Honors, certificates and the ceremony photos.
  honors,

  /// Tips. Shown only when the support mode allows it (see
  /// `PortfolioConfig.support`).
  support,
  contact;

  /// The anchor `#…` links and the header use (the site's ids: `top`,
  /// `work`, …).
  String get anchor => switch (this) {
    hero => 'top',
    projects => 'work',
    _ => name,
  };

  /// The section with this anchor or name (`work` or `projects`), or null.
  static PortfolioSectionId? parse(String value) {
    for (final id in values) {
      if (id.name == value || id.anchor == value) return id;
    }
    return null;
  }
}

/// Builds the content of an app's own section, under its title.
typedef PortfolioSectionBuilder = Widget Function(
  BuildContext context,
  PortfolioTheme theme,
);

/// One section of the page: one of the portfolio's own, or the app's.
///
/// `PortfolioConfig.sections` lists them in display order; a section left out
/// is hidden.
@immutable
sealed class PortfolioSection {
  const PortfolioSection();

  /// One of the portfolio's sections. [titleOverride] replaces its title and
  /// its header link (in every language).
  const factory PortfolioSection.builtIn(
    PortfolioSectionId id, {
    String? titleOverride,
  }) = PortfolioBuiltInSection;

  /// The app's own section, drawn like the others: [eyebrow] (with [icon])
  /// and [title] in the theme's section title style, the theme's spacing, a
  /// header link, then [builder]'s content. [id] must be unique; `#id` links
  /// scroll to it.
  const factory PortfolioSection.custom({
    required String id,
    required String title,
    String? eyebrow,
    IconData? icon,
    required PortfolioSectionBuilder builder,
  }) = PortfolioCustomSection;

  /// The anchor `#…` links and the header use.
  String get anchor;

  /// Whether this is [id] (a built-in section) or has the custom id [id].
  bool matches(Object id);
}

final class PortfolioBuiltInSection extends PortfolioSection {
  const PortfolioBuiltInSection(this.id, {this.titleOverride});

  final PortfolioSectionId id;
  final String? titleOverride;

  @override
  String get anchor => id.anchor;

  @override
  bool matches(Object id) => id == this.id;

  @override
  bool operator ==(Object other) =>
      other is PortfolioBuiltInSection &&
      other.id == id &&
      other.titleOverride == titleOverride;

  @override
  int get hashCode => Object.hash(id, titleOverride);

  @override
  String toString() => 'PortfolioSection.builtIn(${id.name})';
}

final class PortfolioCustomSection extends PortfolioSection {
  const PortfolioCustomSection({
    required this.id,
    required this.title,
    this.eyebrow,
    this.icon,
    required this.builder,
  });

  final String id;
  final String title;
  final String? eyebrow;
  final IconData? icon;
  final PortfolioSectionBuilder builder;

  @override
  String get anchor => id;

  @override
  bool matches(Object id) => id == this.id;

  @override
  String toString() => 'PortfolioSection.custom($id)';
}

/// The website's order: every built-in section.
const List<PortfolioSection> defaultPortfolioSections = [
  PortfolioBuiltInSection(PortfolioSectionId.hero),
  PortfolioBuiltInSection(PortfolioSectionId.projects),
  PortfolioBuiltInSection(PortfolioSectionId.experience),
  PortfolioBuiltInSection(PortfolioSectionId.studio),
  PortfolioBuiltInSection(PortfolioSectionId.about),
  PortfolioBuiltInSection(PortfolioSectionId.languages),
  PortfolioBuiltInSection(PortfolioSectionId.education),
  PortfolioBuiltInSection(PortfolioSectionId.honors),
  PortfolioBuiltInSection(PortfolioSectionId.support),
  PortfolioBuiltInSection(PortfolioSectionId.contact),
];

/// A change to the default order, kept until the page knows that order (the
/// site's portfolio.json may carry its own).
typedef PortfolioSectionEdit = List<PortfolioSection> Function(
  List<PortfolioSection> sections,
);

/// The helpers' edits, as plain functions over a list.
abstract final class PortfolioSectionEdits {
  static PortfolioSectionEdit without(Set<Object> ids) =>
      (s) => [
        for (final section in s)
          if (!ids.any(section.matches)) section,
      ];

  static PortfolioSectionEdit moveBefore(Object id, Object before) => (s) {
    final i = s.indexWhere((x) => x.matches(id));
    if (i < 0 || s.indexWhere((x) => x.matches(before)) < 0) return s;
    final list = [...s];
    final moved = list.removeAt(i);
    list.insert(list.indexWhere((x) => x.matches(before)), moved);
    return list;
  };

  static PortfolioSectionEdit moveAfter(Object id, Object after) => (s) {
    final i = s.indexWhere((x) => x.matches(id));
    if (i < 0 || s.indexWhere((x) => x.matches(after)) < 0) return s;
    final list = [...s];
    final moved = list.removeAt(i);
    list.insert(list.indexWhere((x) => x.matches(after)) + 1, moved);
    return list;
  };

  static PortfolioSectionEdit insertAfter(
    Object after,
    PortfolioSection section,
  ) => (s) {
    final i = s.indexWhere((x) => x.matches(after));
    return [...s]..insert(i < 0 ? s.length : i + 1, section);
  };

  static PortfolioSectionEdit insertBefore(
    Object before,
    PortfolioSection section,
  ) => (s) {
    final i = s.indexWhere((x) => x.matches(before));
    return [...s]..insert(i < 0 ? s.length : i, section);
  };

  static PortfolioSectionEdit replace(Object id, PortfolioSection section) =>
      (s) => [for (final x in s) x.matches(id) ? section : x];
}
