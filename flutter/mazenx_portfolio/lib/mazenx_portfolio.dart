/// Mazen EL-Gayar's portfolio as a Flutter screen.
///
/// Put a [PortfolioPage] in your own screen. Content comes live from
/// https://mazenxelgayar.github.io/portfolio.json (with a bundled copy for the
/// first run and offline use); its look comes from [PortfolioTheme], what it
/// shows from [PortfolioConfig]. See the README.
library;

export 'src/config.dart';
export 'src/data.dart';
export 'src/loader.dart';
export 'src/section.dart';
export 'src/store_support.dart';
export 'src/support.dart';
export 'src/theme.dart';
export 'src/view/portfolio_page.dart'
    show PortfolioPage, PortfolioStoreSupport, PortfolioText;
