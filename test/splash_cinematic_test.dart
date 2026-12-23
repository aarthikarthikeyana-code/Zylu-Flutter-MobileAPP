import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_employee_management/core/theme/zylu_theme.dart';
import 'package:zylu_employee_management/screens/splash_screen.dart';

Future<void> _saveBoundaryPng(
  WidgetTester tester,
  GlobalKey key,
  String outPath,
) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 1.5);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final bytes = byteData!.buffer.asUint8List();
  final file = File(outPath);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes);
}

void main() {
  testWidgets('SplashScreen fits multiple Android screen sizes without overflow',
      (tester) async {
    const sizes = <Size>[
      Size(360, 640), // Compact Android
      Size(412, 915), // Standard Pixel / Android
      Size(480, 1063), // Tall 1080x2392 Android
    ];

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: ZyluTheme.lightTheme,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: const EdgeInsets.only(top: 32, bottom: 24),
            ),
            child: SplashScreen(onFinished: () {}),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 2800));
      expect(tester.takeException(), isNull);
      expect(find.text('Employee'), findsOneWidget);
      expect(find.text('Management'), findsOneWidget);
      expect(find.text('Smart People. Stronger Team.'), findsOneWidget);
    }
  });

  testWidgets('Captures beginning, middle, and end SplashScreen screenshots',
      (tester) async {
    const size = Size(412, 915);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ZyluTheme.lightTheme,
        home: RepaintBoundary(
          key: boundaryKey,
          child: MediaQuery(
            data: const MediaQueryData(
              size: size,
              padding: EdgeInsets.only(top: 28, bottom: 20),
            ),
            child: SplashScreen(onFinished: () {}),
          ),
        ),
      ),
    );

    const outDir =
        r'C:\Users\Admin\.gemini\antigravity\brain\738990a4-4362-4b42-b34c-bc00cb5dff8c\scratch';

    // Beginning (~18% of 5800ms)
    await tester.pump(const Duration(milliseconds: 1050));
    await tester.runAsync(
      () => _saveBoundaryPng(tester, boundaryKey, '$outDir\\splash_begin.png'),
    );

    // Middle (~54% of 5800ms)
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.runAsync(
      () => _saveBoundaryPng(tester, boundaryKey, '$outDir\\splash_middle.png'),
    );

    // End (~93% of 5800ms)
    await tester.pump(const Duration(milliseconds: 2250));
    await tester.runAsync(
      () => _saveBoundaryPng(tester, boundaryKey, '$outDir\\splash_end.png'),
    );
  });
}
