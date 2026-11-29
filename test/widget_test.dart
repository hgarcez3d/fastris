import 'package:flutter_test/flutter_test.dart';

import 'package:fastris/fastris_app.dart';

void main() {
  testWidgets('KIKITRIS renders logo splash, HUD emblem, and switchable controls', (tester) async {
    await tester.pumpWidget(const FastrisApp());
    await tester.pump(const Duration(milliseconds: 100));

    // Verify KIKITRIS branding and Title Splash CTA
    expect(find.text('KIKITRIS'), findsOneWidget);
    expect(find.text('PLAY KIKITRIS'), findsOneWidget);
    expect(find.textContaining('LVL 1/5'), findsOneWidget);

    // Dismiss splash screen via PLAY KIKITRIS button
    await tester.tap(find.text('PLAY KIKITRIS'));
    await tester.pump();
    expect(find.text('PLAY KIKITRIS'), findsNothing);

    // Toggle to 1:1 Relative Drag mode
    await tester.tap(find.text('D-PAD'));
    await tester.pump();

    expect(find.text('1:1 DRAG'), findsOneWidget);
    expect(find.text('1:1 RELATIVE DRAG ZONE'), findsOneWidget);
  });
}
