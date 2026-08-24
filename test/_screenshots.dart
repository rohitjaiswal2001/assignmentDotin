/// Dev utility, not part of the suite - the file name deliberately does not end
/// in `_test.dart` so `flutter test` skips it. Run it by hand to refresh the
/// gallery in the README:
///
///     flutter test test/_screenshots.dart
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_data_hub/app/di/service_locator.dart';
import 'package:health_data_hub/core/theme/app_theme.dart';
import 'package:health_data_hub/features/biomarker/presentation/pages/biomarker_detail_page.dart';
import 'package:health_data_hub/features/phenotype/presentation/pages/phenotype_page.dart';
import 'package:health_data_hub/features/phenotype/presentation/widgets/avatar_button.dart';
import 'package:health_data_hub/features/splash/presentation/pages/splash_page.dart';

Future<void> shoot(WidgetTester tester, String name) =>
    _capture(tester, 'docs/screenshots/$name.png', 2);

/// Frames for the animated strip in the README. They land in build/ so they
/// never get committed.
Future<void> frame(WidgetTester tester, int index) => _capture(
  tester,
  'build/frames/${index.toString().padLeft(3, '0')}.png',
  1,
);

Future<void> _capture(
  WidgetTester tester,
  String path,
  double pixelRatio,
) async {
  final root = tester.binding.rootElement!.renderObject!;
  final repaint = _find(root)!;
  await tester.runAsync(() async {
    final image = await repaint.toImage(pixelRatio: pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

RenderRepaintBoundary? _find(RenderObject node) {
  if (node is RenderRepaintBoundary) return node;
  RenderRepaintBoundary? found;
  node.visitChildren((child) {
    found ??= _find(child);
  });
  return found;
}

Future<void> _loadFonts() async {
  const families = <String, List<String>>{
    'Exo2': [
      'assets/fonts/Exo2-Bold.ttf',
      'assets/fonts/Exo2-Light.ttf',
      'assets/fonts/Exo2-Medium.ttf',
      'assets/fonts/Exo2-Regular.ttf',
      'assets/fonts/Exo2-SemiBold.ttf',
    ],
    'Inter': [
      'assets/fonts/Inter-Bold.ttf',
      'assets/fonts/Inter-ExtraBold.ttf',
      'assets/fonts/Inter-Medium.ttf',
      'assets/fonts/Inter-Regular.ttf',
    ],
    'OpenSans': [
      'assets/fonts/OpenSans-Bold.ttf',
      'assets/fonts/OpenSans-Regular.ttf',
      'assets/fonts/OpenSans-SemiBold.ttf',
    ],
    'Orbitron': [
      'assets/fonts/Orbitron-Bold.ttf',
      'assets/fonts/Orbitron-ExtraBold.ttf',
      'assets/fonts/Orbitron-Medium.ttf',
      'assets/fonts/Orbitron-Regular.ttf',
      'assets/fonts/Orbitron-SemiBold.ttf',
    ],
    'SpaceGrotesk': [
      'assets/fonts/SpaceGrotesk-Bold.ttf',
      'assets/fonts/SpaceGrotesk-Regular.ttf',
    ],
    'SpaceMono': [
      'assets/fonts/SpaceMono-Bold.ttf',
      'assets/fonts/SpaceMono-Regular.ttf',
    ],
  };

  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(
        Future.value(File(path).readAsBytesSync().buffer.asByteData()),
      );
    }
    await loader.load();
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await setupDependencies();
    await _loadFonts();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    // Image.asset decoding needs the real event loop.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> setup(
    WidgetTester tester,
    Widget home, {
    bool settleAfter = true,
  }) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark, home: home, debugShowCheckedModeBanner: false),
    );
    await tester.pump();
    if (settleAfter) {
      await settle(tester);
    } else {
      // Short settle: enough for the artwork to decode, not enough to trip the
      // splash timer.
      await tester.pump(const Duration(milliseconds: 200));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
    }
  }

  // A slow scroll down the heart report, dumped frame by frame so the README
  // can show the page actually moving.
  testWidgets('filmstrip', (tester) async {
    await setup(tester, const PhenotypePage());
    await tester.tap(find.byType(AvatarButton));
    await settle(tester);
    await tester.tap(find.text('Heart'));
    await settle(tester);

    final scroll = find.byType(CustomScrollView);
    var index = 0;
    await frame(tester, index++);
    for (var step = 0; step < 26; step++) {
      await tester.drag(scroll, const Offset(0, -120));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      await frame(tester, index++);
    }
  });

  testWidgets('splash', (tester) async {
    // Stop short of the auto-navigate timer.
    await setup(tester, const SplashPage(), settleAfter: false);
    await shoot(tester, '01-splash');
  });

  testWidgets('phenotype top', (tester) async {
    await setup(tester, const PhenotypePage());
    await settle(tester);
    await shoot(tester, '02-body-overview');

    final scroll = find.byType(CustomScrollView);
    await tester.drag(scroll, const Offset(0, -560));
    await settle(tester);
    await shoot(tester, '03-body-chart');

    await tester.drag(scroll, const Offset(0, -700));
    await settle(tester);
    await shoot(tester, '04-body-immunity');
  });

  testWidgets('organ screen', (tester) async {
    await setup(tester, const PhenotypePage());
    await tester.tap(find.byType(AvatarButton));
    await settle(tester);
    await tester.tap(find.text('Heart'));
    await settle(tester);
    await shoot(tester, '05-heart-overview');

    final scroll = find.byType(CustomScrollView);
    await tester.drag(scroll, const Offset(0, -620));
    await settle(tester);
    await shoot(tester, '06-heart-dial');

    await tester.drag(scroll, const Offset(0, -900));
    await settle(tester);
    await shoot(tester, '07-heart-recommendation');

    await tester.drag(scroll, const Offset(0, -900));
    await settle(tester);
    await shoot(tester, '08-heart-risks');
  });

  testWidgets('lungs', (tester) async {
    await setup(tester, const PhenotypePage());
    await tester.tap(find.byType(AvatarButton));
    await settle(tester);
    await tester.tap(find.text('Lungs'));
    await settle(tester);
    await shoot(tester, '09-lungs-overview');
  });

  testWidgets('drawer', (tester) async {
    await setup(tester, const PhenotypePage());
    await tester.tap(find.byType(AvatarButton));
    await settle(tester);
    await shoot(tester, '10-organ-drawer');
  });

  testWidgets('detail', (tester) async {
    await setup(tester, const BiomarkerDetailPage(biomarkerId: 'mentzer'));
    await settle(tester);
    await shoot(tester, '11-biomarker-detail');

    final scroll = find.byType(CustomScrollView);
    await tester.drag(scroll, const Offset(0, -520));
    await settle(tester);
    await shoot(tester, '12-biomarker-about');
  });
}
