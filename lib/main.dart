import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/ads/fullscreen_ads.dart';
import 'core/ads/ad_config.dart';
import 'core/state/app_state.dart';

class _AdLifecycle extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) FullScreenAds.onAppPaused();
    if (state == AppLifecycleState.resumed) FullScreenAds.onAppResumed();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initFirebase();
  final prefs = await SharedPreferences.getInstance();

  // Smart review prompt: on the 2nd open, 3 seconds after launch.
  final opens = (prefs.getInt('open_count') ?? 0) + 1;
  await prefs.setInt('open_count', opens);
  if (opens == 2) {
    Future.delayed(const Duration(seconds: 3), () async {
      try {
        final r = InAppReview.instance;
        if (await r.isAvailable()) await r.requestReview();
      } catch (_) {
        // Review prompt is best-effort only.
      }
    });
  }

  if (AdConfig.enabled && !kIsWeb) {
    // Tracking prompt, then consent (EEA/UK), then the ads SDK. Never block
    // app start on it.
    unawaited(_startAds());
  }

  WidgetsBinding.instance.addObserver(_AdLifecycle());
  // A failing widget must never hand the user a blank grey screen. In release
  // Flutter paints a plain grey box with no information; show the exception and
  // the first frames of the stack instead, so a report comes with the cause.
  ErrorWidget.builder = (details) => _BuildErrorCard(details);

  runApp(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const KpssAlesApp(),
    ),
  );
}

/// iOS only: ask for tracking permission at least 1.2 seconds after launch,
/// once the app is active, before any ad request.
Future<void> _askTrackingPermission() async {
  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  try {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (await AppTrackingTransparency.trackingAuthorizationStatus ==
        TrackingStatus.notDetermined) {
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  } catch (_) {
    // Ads continue without tracking consent.
  }
}

Future<void> _startAds() async {
  await _askTrackingPermission();
  Future<void> startAdsWhenAllowed([int attempt = 0]) async {
    // canRequestAds() reflects the UMP state, so this stays policy-safe:
    // it only starts the SDK when consent is not required or was given.
    // A single false here used to leave the app with no ads for the whole
    // session, so re-check and retry with backoff instead of checking once.
    var allowed = false;
    try {
      allowed = await ConsentInformation.instance.canRequestAds();
    } catch (_) {
      // Treat an SDK error as "not yet": the retry below covers it.
    }
    if (!allowed) {
      if (attempt < 4) {
        await Future<void>.delayed(Duration(seconds: 3 * (attempt + 1)));
        return startAdsWhenAllowed(attempt + 1);
      }
      debugPrint('Ads: consent not granted after ${attempt + 1} checks');
      return;
    }
    try {
      await MobileAds.instance.initialize();
      AdConfig.adsReady.value = true;
      FullScreenAds.start();
    } catch (e) {
      debugPrint('MobileAds init failed: $e');
      if (attempt < 4) {
        await Future<void>.delayed(Duration(seconds: 3 * (attempt + 1)));
        return startAdsWhenAllowed(attempt + 1);
      }
    }
  }

  ConsentInformation.instance.requestConsentInfoUpdate(
    ConsentRequestParameters(),
    () async {
      await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
      await startAdsWhenAllowed();
    },
    (_) {
      // Consent-info failure must not silently kill ads: start when allowed.
      startAdsWhenAllowed();
    },
  );
}

/// Firebase (shared RoidNet project): Analytics is automatic, Crashlytics
/// gets Flutter and platform errors. Never blocks or crashes app start.
Future<void> _initFirebase() async {
  if (kIsWeb) return;
  try {
    await Firebase.initializeApp();
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (e) {
    debugPrint('Firebase init skipped: $e');
  }
}

/// Shown in place of Flutter's grey box when a build throws.
class _BuildErrorCard extends StatelessWidget {
  const _BuildErrorCard(this.details);
  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    final stack =
        details.stack?.toString().split('\n').take(6).join('\n') ?? '';
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        color: const Color(0xFFFDF3E7),
        alignment: Alignment.topLeft,
        padding: const EdgeInsets.fromLTRB(14, 40, 14, 14),
        child: SingleChildScrollView(
          child: Text(
            'Build error\n\n${details.exceptionAsString()}\n\n$stack',
            style: const TextStyle(
              fontSize: 12,
              height: 1.35,
              color: Color(0xFF7A1F1F),
            ),
          ),
        ),
      ),
    );
  }
}
