// RTL check for the Arabic UI. Fonts come from the SDK and, for Arabic
// glyphs, from NOTO_DIR when set (goldens only render in that case).
//   NOTO_DIR=/usr/share/fonts/truetype/noto FLUTTER_ROOT=... \
//     flutter test test/rtl_ar_test.dart --update-goldens
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kpssales/core/state/app_state.dart';
import 'package:kpssales/core/theme/app_theme.dart';
import 'package:kpssales/features/home/home_page.dart';
import 'package:kpssales/features/settings/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _fonts() async {
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final inter = FontLoader('Inter')
    ..addFont(
      Future.value(
        File('assets/fonts/Inter.ttf').readAsBytesSync().buffer.asByteData(),
      ),
    );
  await inter.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      Future.value(
        File('$dir/MaterialIcons-Regular.otf')
            .readAsBytesSync()
            .buffer
            .asByteData(),
      ),
    );
  await icons.load();
  final noto = Platform.environment['NOTO_DIR'];
  if (noto != null) {
    final f = File('$noto/NotoNaskhArabic-Regular.ttf');
    for (final fam in ['NotoNaskhArabic']) {
      final l = FontLoader(fam)
        ..addFont(Future.value(f.readAsBytesSync().buffer.asByteData()));
      await l.load();
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final page in ['settings', 'home']) {
    testWidgets('Arabic $page renders right-to-left', (tester) async {
      await _fonts();
      SharedPreferences.setMockInitialValues({
        'progress_v1': '{"localeCode":"ar","onboarded":true}',
      });
      final prefs = await SharedPreferences.getInstance();
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [prefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(Brightness.light),
            locale: const Locale('ar'),
            supportedLocales: const [Locale('tr'), Locale('ar')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: page == 'settings' ? const SettingsPage() : const HomePage(),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 2)),
      );
      await tester.pumpAndSettle();
      final ctx = tester.element(find.byType(Scaffold).first);
      expect(Directionality.of(ctx), TextDirection.rtl);
      if (Platform.environment['NOTO_DIR'] != null) {
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('screenshots/ar_$page.png'),
        );
      }
    });
  }
}
