import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:liquid_glass_flutter/liquid_glass_flutter.dart';

void main() {
  group('LiquidGlassFilter', () {
    testWidgets('builds and renders child', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LiquidGlassFilter(
              child: SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      );
      expect(find.byType(LiquidGlassFilter), findsOneWidget);
      expect(find.byType(SizedBox), findsOneWidget);
    });

    test('precache completes or fails when shader asset not in test bundle', () async {
      // In test env the package shader asset may not be bundled; both outcomes are ok.
      try {
        await LiquidGlassFilter.precache();
      } catch (_) {
        // Asset not found in test bundle is expected.
      }
    });
  });
}
