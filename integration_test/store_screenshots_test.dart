// Screenshot per App Store / Google Play, fatti dalla demo dichiarata.
//
//   flutter test integration_test/store_screenshots_test.dart -d <simulatore>
//
// Scrive i PNG in /tmp/lemani_shots (il simulatore iOS vede il disco del Mac).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:threemojo_app/features/nearby/presentation/widgets/cmp_nearby_person_tile.dart';
import 'package:threemojo_app/main.dart' as app;

const _outDir = '/tmp/lemani_shots';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pump(const Duration(milliseconds: 600));
    final bytes = await binding.takeScreenshot(name);
    await File('$_outDir/$name.png').writeAsBytes(bytes);
  }

  // Lascia passare tempo vero (animazioni, canali nativi, timer dell'app).
  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('store screenshots', (tester) async {
    // Niente fascetta DEBUG negli screenshot e testi in inglese (scheda en-US).
    WidgetsApp.debugAllowBannerOverride = false;
    tester.platformDispatcher.localesTestValue = const [ui.Locale('en')];
    tester.platformDispatcher.localeTestValue = const ui.Locale('en');

    app.main();
    await wait(tester, 8);
    await shot(tester, '00_start');

    await tester.tap(find.text('How does it work? Try the demo').first);
    await wait(tester, 6);
    // Sblocca la demo: niente blur né paywall negli screenshot (l'app è gratuita).
    await tester.tap(find.text('Unlock (demo)').first);
    await wait(tester, 3);
    await tester.tap(find.text('Unlock for free'));
    await wait(tester, 8); // aspetta che sparisca lo snackbar d'esito
    await shot(tester, '01_nearby');

    // Tocca la prima persona: tendina con le proposte.
    await tester.tap(find.byType(CmpNearbyPersonTile).first);
    await wait(tester, 2);
    await shot(tester, '02_proposals');

    // Manda la proposta: nella demo l'altra persona risponde sì.
    await tester.tap(find.text('A quick chat'));
    await wait(tester, 8);
    await shot(tester, '03_match');

    // Due messaggi: la demo risponde con frasi automatiche semplici.
    await tester.enterText(find.byType(TextField).last,
        'Hi! I\'m by the entrance, want a quick coffee?');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byIcon(Icons.send));
    await wait(tester, 8);
    // Chiude la tastiera: negli screenshot non compare e lascerebbe un vuoto.
    FocusManager.instance.primaryFocus?.unfocus();
    await wait(tester, 2);
    await shot(tester, '04_chat');

    // Menu "…": Blocca e Segnala (linee guida Apple 1.2).
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await wait(tester, 2);
    await shot(tester, '05_safety_menu');
  });
}
