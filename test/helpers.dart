import 'dart:io';
import 'dart:ui' as ui;

import 'package:applications/data/providers.dart';
import 'package:applications/data/repository.dart';
import 'package:applications/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pass --dart-define=SHOTS=/some/dir to save a PNG of each visited screen.
const shotsDir = String.fromEnvironment('SHOTS');

Future<void> loadFonts() async {
  final loader = FontLoader('Inter');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    loader.addFont(rootBundle.load('assets/fonts/Inter-$w.ttf'));
  }
  await loader.load();
}

Future<void> startApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = const FakeViewPadding(top: 44, bottom: 34);
  tester.view.viewPadding = const FakeViewPadding(top: 44, bottom: 34);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: const ValueKey('shot'),
      child: ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(const MockRepository(delay: Duration.zero)),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

Future<void> shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  if (shotsDir.isEmpty) return;
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$shotsDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// Scrolls to the widget if needed, taps it and waits.
Future<void> tap(WidgetTester tester, Object target) async {
  final finder = switch (target) {
    String text => find.text(text),
    Finder f => f,
    _ => throw ArgumentError(target),
  };
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder.last);
  await tester.pumpAndSettle();
  await tester.tap(finder.last);
  await tester.pumpAndSettle();
}

Finder seat(String id) => find.byKey(ValueKey('seat-$id'));
Finder get back => find.byKey(const ValueKey('back'));
