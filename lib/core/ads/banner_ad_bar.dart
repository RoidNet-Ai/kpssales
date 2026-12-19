import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../billing/billing.dart';
import 'ad_config.dart';
import 'fullscreen_ads.dart';

/// Adaptive banner for the bottom of a screen. Collapses to nothing when ads
/// are disabled, unsupported (web) or while no ad has loaded, so the layout
/// never shows an empty box.
class BannerAdBar extends ConsumerStatefulWidget {
  const BannerAdBar({super.key});

  @override
  ConsumerState<BannerAdBar> createState() => _BannerAdBarState();
}

class _BannerAdBarState extends ConsumerState<BannerAdBar> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  bool _loading = false;
  int _failures = 0;
  Timer? _retry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested || !AdConfig.enabled || kIsWeb) return;
    _requested = true;
    // Consent first: wait until the consent flow lets ads start.
    FullScreenAds.fullScreenClosed.addListener(_onFullScreenClosed);
    if (AdConfig.adsReady.value) {
      _load();
    } else {
      AdConfig.adsReady.addListener(_onReady);
    }
  }

  void _onReady() {
    if (AdConfig.adsReady.value) {
      AdConfig.adsReady.removeListener(_onReady);
      if (mounted) _load();
    }
  }

  /// A full-screen ad just closed: drop the stale banner and ask again, so the
  /// strip comes back instead of staying empty for the rest of the session.
  void _onFullScreenClosed() {
    if (!mounted || !AdConfig.enabled || kIsWeb) return;
    _failures = 0;
    _reload();
  }

  void _reload() {
    final old = _ad;
    setState(() {
      _ad = null;
      _loaded = false;
    });
    old?.dispose();
    _load();
  }

  void _scheduleRetry() {
    _retry?.cancel();
    if (_failures >= 3) return;
    _retry = Timer(Duration(seconds: 10 * (1 << _failures)), () {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    if (_loading) return;
    _loading = true;
    final width = MediaQuery.of(context).size.width.truncate();
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) {
      _loading = false;
      return;
    }
    final ad = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: size,
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          _loading = false;
          _failures = 0;
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _loading = false;
          if (!mounted) return;
          _failures++;
          setState(() {
            _loaded = false;
            _ad = null;
          });
          _scheduleRetry();
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  @override
  void dispose() {
    _retry?.cancel();
    FullScreenAds.fullScreenClosed.removeListener(_onFullScreenClosed);
    AdConfig.adsReady.removeListener(_onReady);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(billingProvider).pro) return const SizedBox.shrink();
    if (!AdConfig.enabled || kIsWeb) return const SizedBox.shrink();
    final ad = _ad;
    final loaded = _loaded && ad != null;
    return SafeArea(
      top: false,
      child: SizedBox(
        width: double.infinity,
        height: loaded ? ad.size.height.toDouble() : 0,
        child: loaded ? AdWidget(ad: ad) : const SizedBox.shrink(),
      ),
    );
  }
}
