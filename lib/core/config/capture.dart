import 'package:flutter/foundation.dart';

/// A store-capture build starts no third-party SDK.
///
/// The capture is a widget test, and a widget test on a machine with a network
/// and no store can wait forever inside one of these SDKs: the same harness that
/// writes eleven frames in two minutes locally hung for twenty-five minutes on a
/// runner before the first frame. Ads, Firebase and RevenueCat are all
/// initialised from main(), so one switch there covers them.
///
/// Only the screenshots workflow passes this define; a release build never sets
/// it, so shipped users get the SDKs exactly as before.
const bool captureMode =
    bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;
