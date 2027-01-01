# Changelog

## Unreleased

- Uses `material_ui` instead of Flutter's deprecated `material.dart`. Needs Flutter 3.47 or newer.
- The hero on a phone is tidy: the main buttons full width, the email and phone in one card, and
  the links two by two.
- A project's label sits above its picture instead of over it, so logos show whole.
- The education photo shows whole, not cropped.
- Support tiers: each can have its own icon (`PortfolioTierOffer.icon`), beside its name, on a
  smaller card without the empty space.
- A tier's price and its period shrink to fit the card instead of being cut off with "…".
- `PortfolioStoreSupport` (optional): tips and a monthly membership through an app's store
  billing, for its `supportBuilder`. Sign-in card, where the person stands, a one-time / monthly
  switch and the tiers as cards (two columns on a phone, more on wider windows), in the page's
  look. The app passes the words (`PortfolioStoreSupportLabels`), its standing
  (`PortfolioSupporterStanding`) and the tiers (`PortfolioTierOffer`, with an optional `period`).
- On a wide window, an app's own support widget (`PortfolioSupport.custom`, section style) sits
  beside the title and note in a centred column, instead of a narrow column at the edge.
- The header can start with a back arrow (`onBack`), hide while scrolling down
  (`hideHeaderOnScroll`), and drop its logo (`showLogo`) or section links (`showMenu`).
- `supportStyle: PortfolioSupportStyle.fullScreen`: support as the whole first screen, with a
  "See my work" button and a bouncing arrow that scroll on to the portfolio.
- Each picture can say how it is cropped (`"align": "top"` in `portfolio.json`, from the site's
  `data-align`): `PortfolioImage.alignment`, and `PortfolioImageSpec.alignment` for apps with
  their own `imageBuilder`. The education photo keeps the top, so heads aren't cut off.
- An app logo with its own background (Penguin Staff's orange square) fills its tile edge to
  edge (`"fills": true` in `portfolio.json`, from the site's `app-logo-fill` class), with no
  dark frame around it.
- The support links are the page's filled buttons (fill, white text, radius and hover), not
  white cards.

## 0.1.0 - 2026-12-10

- First version: the portfolio as a Flutter screen, with every section of
  mazenxelgayar.github.io (work, experience, MazenX Studio, about and toolkit, languages,
  education, honors, contact, support).
- Content loads live from https://mazenxelgayar.github.io/portfolio.json, cached through
  callbacks, with a bundled copy for the first run and offline use. Images load from the site
  with bundled fallbacks.
- 12 languages; right to left for Arabic.
- Full theming (`PortfolioTheme`): every colour, a text style per role, shapes, spacing, icons,
  motion, plus builders to swap buttons, chips, images, section titles and project cards.
- Support section follows store rules (`PortfolioSupport`): payment links never on Android or
  iOS; apps there pass their own store-billing widget.
- Sections as a list (`PortfolioConfig.sections`): reorder, hide, rename (`titleOverride`) and
  add the app's own (`PortfolioSection.custom`), with helpers (`without`, `moveBefore`,
  `insertAfter`…). Apps on `PortfolioConfig.defaults()` follow the site's order from the JSON.
- The site's header: section links, language menu, light / dark switch and "Let's talk". Apps
  with their own settings hide the language menu and the switch.
