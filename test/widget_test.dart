import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import 'package:fastris/fastris_app.dart';

void main() {
  testWidgets('KIKITRIS renders logo splash, HUD emblem, and survives continuous arrow-hold stress', (tester) async {
    await tester.pumpWidget(const FastrisApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('KIKITRIS'), findsOneWidget);
    expect(find.text('PLAY KIKITRIS'), findsOneWidget);
    expect(find.textContaining('LVL 1/5'), findsOneWidget);

    // Dismiss splash screen via PLAY KIKITRIS button
    await tester.tap(find.text('PLAY KIKITRIS'));
    await tester.pump();
    expect(find.text('PLAY KIKITRIS'), findsNothing);

    // Stress-test holding each movement arrow continuously for 150 frames each!
    for (final arrowIcon in [
      Icons.keyboard_arrow_left_rounded,
      Icons.keyboard_arrow_right_rounded,
      Icons.keyboard_arrow_up_rounded,
      Icons.keyboard_arrow_down_rounded,
    ]) {
      final center = tester.getCenter(find.byIcon(arrowIcon).last);
      final gesture = await tester.startGesture(center);
      for (int frame = 0; frame < 150; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 16));
    }

    // Toggle to 1:1 Relative Drag mode
    await tester.tap(find.text('D-PAD'));
    await tester.pump();

    expect(find.text('1:1 DRAG'), findsOneWidget);
    expect(find.text('1:1 RELATIVE DRAG ZONE'), findsOneWidget);
  });
}
