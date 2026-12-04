import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stepper/core/app_theme.dart';
import 'package:stepper/widgets/step_ring.dart';

void main() {
  setUpAll(() {
    AppText.enableGoogleFonts = false;
  });

  testWidgets('StepRing menampilkan langkah, target, dan persentase', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 280,
              height: 280,
              child: StepRing(steps: 8621, target: 10000),
            ),
          ),
        ),
      ),
    );

    expect(find.text('8.621'), findsOneWidget);
    expect(find.text('Target : 10.000 langkah'), findsOneWidget);
    expect(find.text('86,21% Tercapai'), findsOneWidget);
  });
}
