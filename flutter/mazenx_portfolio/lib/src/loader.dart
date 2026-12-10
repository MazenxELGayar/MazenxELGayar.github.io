import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'config.dart';
import 'data.dart';

/// Where the portfolio's content comes from, and in which order.
///
/// [load] gives the cached copy (or, without one, the bundled copy) right
/// away, then the live copy from the site when it arrives and differs. A
/// failed fetch or a broken file is skipped: the page keeps what it has.
class PortfolioLoader {
  PortfolioLoader({
    required this.config,
    http.Client? client,
    AssetBundle? bundle,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client,
       _bundle = bundle;

  /// The bundled copy, inside this package.
  static const bundledAsset = 'packages/mazenx_portfolio/assets/portfolio.json';

  final PortfolioConfig config;
  final http.Client? _client;
  final AssetBundle? _bundle;
  final Duration timeout;

  /// The copy that ships with the package.
  Future<PortfolioData> bundled() async => PortfolioData.parse(
    await (_bundle ?? rootBundle).loadString(bundledAsset),
  );

  /// The cached copy, then the live one when it's new.
  Stream<PortfolioData> load() async* {
    String? shown;
    final cached = await _readCache();
    if (cached != null) {
      try {
        yield PortfolioData.parse(cached);
        shown = cached;
      } on FormatException {
        // A broken cache: fall through to the bundled copy.
      }
    }
    if (shown == null) yield await bundled();
    if (!config.loadLive) return;
    final live = await fetchLive();
    if (live == null || live == shown) return;
    final PortfolioData data;
    try {
      data = PortfolioData.parse(live);
    } on FormatException {
      return;
    }
    yield data;
    try {
      await config.writeCache?.call(live);
    } catch (_) {
      // The cache is a nice-to-have.
    }
  }

  /// The live portfolio.json, or null when it can't be fetched.
  Future<String?> fetchLive() async {
    final client = _client ?? http.Client();
    try {
      final response = await client
          .get(Uri.parse(config.liveUrl))
          .timeout(timeout);
      if (response.statusCode != 200) return null;
      return utf8.decode(response.bodyBytes);
    } catch (_) {
      return null;
    } finally {
      if (_client == null) client.close();
    }
  }

  Future<String?> _readCache() async {
    try {
      return await config.readCache?.call();
    } catch (_) {
      return null;
    }
  }
}
