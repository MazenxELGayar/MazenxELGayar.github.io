# mazenx_portfolio

Mazen EL-Gayar's portfolio ([mazenxelgayar.github.io](https://mazenxelgayar.github.io)) as a Flutter widget, for
his own apps' "About the developer" screens. It shows the site's sections in the site's order, in the site's 12
languages (Arabic right to left), in light and dark mode, and stays current without an app update.

- **Live content.** The page reads `https://mazenxelgayar.github.io/portfolio.json`, which the site builds from its
  own `index.html` on every deploy. The last copy fetched is kept in the app's cache (if the app gives one), and a
  copy bundled in the package covers the first start and offline use.
- **Images** load from the site, with the bundled copy shown while loading, offline, or on error.
- **Sections** can be reordered, hidden, renamed, and the app can add its own.
- **Theming** covers every colour, text style, size, icon and animation, plus builders for buttons, chips, images,
  section titles and project cards.

All rights reserved (see `LICENSE`): for Mazen's own apps only.

## Add it to an app

```yaml
dependencies:
  mazenx_portfolio:
    git:
      url: https://github.com/MazenxELGayar/MazenxELGayar.github.io.git
      path: flutter/mazenx_portfolio
      ref: main
```

`pubspec.lock` pins the commit an app builds with. To take a newer package (new sections, a fix, new bundled
content), run in the app:

```bash
fvm flutter pub upgrade mazenx_portfolio
```

The content itself (text, projects, links, images, the site's section order) needs no upgrade: it comes from the
live JSON.

## Use it

`PortfolioPage` draws no `Scaffold` and no app bar: put it in your own screen.

```dart
Scaffold(
  appBar: AppBar(title: const Text('About the developer')),
  body: PortfolioPage(
    languageCode: 'en',          // the app's language
    theme: myLightTheme,         // optional, see Theming
    darkTheme: myDarkTheme,
    dark: isDarkMode,            // null: the platform's mode
    config: PortfolioConfig.defaults(
      showLanguagePicker: false, // the app has its own language setting
      showThemeToggle: false,    // and its own light / dark setting
      hiddenProjects: {'myflix'},
      readCache: () async => prefs.getString('portfolio'),
      writeCache: (json) => prefs.setString('portfolio', json),
    ),
  ),
)
```

### The header

A pinned header like the site's: logo and name, the section links, a language menu, a light / dark switch and
"Let's talk". On narrow windows the links fold into a menu and the controls shrink to icons.

- `showLanguagePicker: false` / `showThemeToggle: false` hide those controls (apps with their own settings).
- Passing only `theme` (no `darkTheme`) uses that one look and hides the switch.
- `onLanguageChanged` / `onDarkChanged` tell the app when someone uses the controls.
- `showHeader: false` hides the whole header.
- `onBack: () => Navigator.pop(context)` puts a back arrow at the start of the header (an app's own page, no app bar needed).
- `supportStyle: PortfolioSupportStyle.fullScreen` makes the support section the whole first screen (made for phone apps), centred, with the photo, with a "See my work" button and a bouncing arrow that scroll on to the next section. Put support first with `.moveBefore(PortfolioSectionId.support, PortfolioSectionId.hero)`.
- `hideHeaderOnScroll: true` slides the header away while scrolling down and brings it back when scrolling up.
- `showLogo` / `showMenu: false` drop the logo or the section links and "Let's talk". The logo hides by default next to a back arrow.

## Sections: reorder, hide, rename, add

`PortfolioConfig.sections` is the list of sections, in display order. A section left out is hidden. The built-in
ones are `PortfolioSectionId`: `hero`, `projects`, `experience`, `studio`, `about`, `languages`, `education`,
`honors`, `support`, `contact` (the footer always closes the page).

**The site's order.** With `PortfolioConfig.defaults()` (or `PortfolioConfig()`), `sections` is null: the page uses
the order the live `portfolio.json` carries, so reordering `<section>`s on the website reorders these apps too.
The helpers below edit that order. An app that sets `sections` itself keeps its own order, whatever the site does.

```dart
// Hide
PortfolioConfig.defaults().without({PortfolioSectionId.studio, PortfolioSectionId.honors});

// Reorder
PortfolioConfig.defaults()
    .moveBefore(PortfolioSectionId.contact, PortfolioSectionId.projects)
    .moveAfter(PortfolioSectionId.languages, PortfolioSectionId.education);

// Rename (in every language)
PortfolioConfig.defaults().replace(
  PortfolioSectionId.experience,
  const PortfolioSection.builtIn(PortfolioSectionId.experience, titleOverride: 'Career'),
);

// Add the app's own section
PortfolioConfig.defaults().insertAfter(
  PortfolioSectionId.projects,
  PortfolioSection.custom(
    id: 'faq',                 // unique; `#faq` links scroll to it
    eyebrow: 'Questions',
    title: 'Asked often',
    icon: Icons.help_outline,
    builder: (context, theme) => Text('…', style: theme.style(PortfolioTextRole.body)),
  ),
);

// Or a fixed list: this exact order, nothing else, the site's order ignored
const PortfolioConfig(sections: [
  PortfolioSection.builtIn(PortfolioSectionId.hero),
  PortfolioSection.builtIn(PortfolioSectionId.projects),
  PortfolioSection.builtIn(PortfolioSectionId.contact),
]);
```

| Helper | Does |
| --- | --- |
| `without({ids})` | Hides these sections (built-in ids or custom ids) |
| `moveBefore(id, before)` / `moveAfter(id, after)` | Moves a section |
| `insertBefore(id, section)` / `insertAfter(id, section)` | Adds a section (at the end when `id` isn't shown) |
| `replace(id, section)` | Puts a section in another's place (e.g. with a `titleOverride`) |

A custom section looks like the built-in ones: the theme's section title (eyebrow, icon, title), spacing and
content width, and a link in the header. Its builder gets the `PortfolioTheme`, so its content can use the same
colours and text styles (`theme.style(PortfolioTextRole.body)`, `theme.accent`, `theme.size(16)`).

Sections with nothing to show stay out even when listed: `projects` with every project hidden, and `support` when
the support mode hides it (below).

## Support (tips) and the stores

Store rules differ, so the app chooses how the support section behaves with `PortfolioConfig.support`:

| Mode | Shows |
| --- | --- |
| `PortfolioSupport.links` | InstaPay and PayPal links (the site's) |
| `PortfolioSupport.custom` | The note, then `supportBuilder`'s widget (the app's own store tips) |
| `PortfolioSupport.hidden` | Nothing; the section is left out |

`PortfolioSupport.forPlatform(hasStoreBilling: …)` picks the safe one:

- **Android and iOS:** `custom` when the app sells tips through the store's billing, otherwise `hidden`. Never
  `links`: Google Play and the App Store don't allow outside payment links for digital tips.
- **Web, Windows, macOS, Linux:** `links`.

Leaving `support` null uses `forPlatform(hasStoreBilling: false)`.

**Microsoft Store.** An app that shows the `links` mode on Windows and is listed in the Microsoft Store should tick
this box in Partner Center (Properties, then Product declarations): "This app allows users to make purchases, but
does not use the Microsoft Store commerce system". Or use `custom` / `hidden` on that build.

## Config

| Field | Default | What it does |
| --- | --- | --- |
| `sections` | null (site's order) | The sections in order; left out = hidden |
| `showHeader` | true | The pinned header |
| `showLanguagePicker` | true | The header's language menu |
| `showThemeToggle` | true | The header's light / dark switch |
| `showLogo` | null | The header's logo (and name on wide windows); null: shown unless there's a back arrow |
| `showMenu` | true | The header's section links and "Let's talk" |
| `supportStyle` | section | `fullScreen`: support as the whole first screen with "See my work" |
| `hideHeaderOnScroll` | false | Hide the header while scrolling down |
| `onBack` | null | A back arrow at the start of the header |
| `support` | null (`forPlatform`) | The support mode |
| `supportBuilder` | null | The `custom` support widget |
| `hiddenProjects` | `{}` | Project or game ids to leave out (`id` in portfolio.json) |
| `readCache` / `writeCache` | null | Keep the last live JSON (e.g. in SharedPreferences) |
| `liveUrl` | the site's portfolio.json | Where the live content comes from |
| `loadLive` | true | False: cached or bundled content only |
| `networkImages` | true | False: bundled images only |
| `onOpenLink` | url_launcher | Opens links, `mailto:` and `tel:` |

## Theming

Start from a preset and change what you need:

```dart
final theme = PortfolioTheme.myflixDark().copyWith(
  accent: Colors.teal,
  fontFamily: 'Inter',
  displayFontFamily: 'Bebas Neue',
  styles: {PortfolioTextRole.sectionTitle: const TextStyle(fontSize: 56)},
);
```

Presets: `PortfolioTheme.myflixDark()`, `PortfolioTheme.myflixLight()`, `PortfolioTheme.fromMaterial(Theme.of(context))`,
and `PortfolioTheme(accent:, background:, surface:, text:)`, which derives every other colour from those four.

### Colours

| Field | Used for |
| --- | --- |
| `accent` | Numbers, eyebrows, the accent part of titles, outlined buttons |
| `accentGradient` | The hero picture's glow and accent bars |
| `background` | Behind the page |
| `surface` | Cards and tiles |
| `cardBorder` | Card and pill borders |
| `text` | Main text |
| `secondaryText` | Notes, descriptions, captions |
| `muted` | Dates, labels, the quietest text |
| `link` | Text links and outlined buttons' text |
| `chipBackground` / `chipText` | Tag pills |
| `divider` | Lines between rows and under the header |
| `buttonBackground` / `buttonText` | Filled (main) buttons |
| `focusRing` | The ring around what has keyboard or D-pad focus |

### Text

| Field | Does |
| --- | --- |
| `fontFamily` | Body font (null: the app's) |
| `displayFontFamily` | Titles, names and big numbers (null: `fontFamily`) |
| `bodyStyle` / `displayStyle` | Merged under every body / display role (e.g. a Google Fonts style) |
| `textScale` | Multiplies every font size |
| `styles` | Per-role styles merged over the defaults: set only what changes |

Text roles (`PortfolioTextRole`): `heroName`, `heroTagline`, `eyebrow`, `sectionTitle`, `sectionSubtitle`,
`cardTitle`, `cardSubtitle`, `body`, `caption`, `chip`, `button`, `link`, `statNumber`, `statLabel`, `date`,
`languageName`, `languageLevel`, `footer`. Display roles (in `displayFontFamily`): `heroName`, `heroTagline`,
`sectionTitle`, `cardTitle`, `statNumber`, `languageName`.

`theme.style(role)` gives the final style of a role, for use in builders and custom sections.

### Sizes and shapes

| Field | Does |
| --- | --- |
| `size` / `fontSize` / `displayFontSize` | Turn design sizes into logical pixels (e.g. `(v) => v.w` with ScreenUtil) |
| `cardRadius`, `chipRadius`, `buttonRadius`, `imageRadius` | Corner radii |
| `avatarSize` | The hero photo on wide windows |
| `sectionSpacing` | Space between sections |
| `cardPadding` | Inside cards |
| `pagePadding` | Around the page (null: a gutter plus the bottom safe area) |
| `gridMaxItemWidth`, `gridGap` | Card grids: wider windows get more columns |
| `contentMaxWidth` | The content column's widest width |
| `borderWidth`, `focusWidth` | Lines and the focus ring |
| `cardShadow` | Card shadows |

### Icons and motion

| Field | Does |
| --- | --- |
| `icons` | Replace icons by name: `section.work`, `section.contact`…, `linkedin`, `github`, `whatsapp`, `studio`, `store`, `certificate`, `code`, `download`, `email`, `phone`, `instapay`, `paypal`, `website`, `copy`, `top`, `expand`, `collapse` |
| `showIcons` | False: buttons and headings without icons |
| `animate` | False: no expand or scroll animations |
| `animationDuration` | Their length |

### Builders

Each gets the default widget too, to wrap or ignore.

| Builder | Gets | Replaces |
| --- | --- | --- |
| `buttonBuilder` | `PortfolioButtonSpec` (label, onPressed, kind: filled / outlined / text, icon) | Every button |
| `chipBuilder` | the label | Tag pills |
| `imageBuilder` | `PortfolioImageSpec` (url, bundled asset, fit, size, tint, defaultImage) | Every picture |
| `sectionTitleBuilder` | `PortfolioSectionTitleSpec` (section, eyebrow, title, accent, note, defaultTitle) | Section headings |
| `projectCardBuilder` | the `PortfolioProject` and the default card | Project and game cards |
| `PortfolioConfig.supportBuilder` | context | The support content in `custom` mode |

Inside a builder, `PortfolioText.of(context, someString)` gives a portfolio text in the page's language.

## The content (portfolio.json)

The site's deploy runs `node tools/build-portfolio-json.mjs portfolio.json`, which reads `index.html`,
`translations.js` and `styles.css` and writes every section's content, the 12 languages' strings and the section
order. To refresh the copy bundled in this package (do it before tagging a release):

```bash
node tools/build-portfolio-json.mjs flutter/mazenx_portfolio/assets/portfolio.json
```

Format, version 2: text is `{"k": key}` (translated) or `{"t": literal}`; accent parts of titles are wrapped in
`<em>`; pictures are `{src, srcDark?, darkTint?, lightTint?, alt?}`; links are `{text, url, icon}`, and `#…` urls
scroll to a section. Bundled pictures live in `assets/images/`, named after the site's file.

## Develop

```bash
fvm dart format lib test
fvm flutter analyze
fvm flutter test
```
