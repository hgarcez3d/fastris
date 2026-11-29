import 'package:flutter_test/flutter_test.dart';

import 'package:fastris/fastris_app.dart';

void main() {
  testWidgets('FastrisApp renders HUD and switchable controls', (tester) async {
    await tester.pumpWidget(const FastrisApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('LVL 1/5'), findsOneWidget);
    expect(find.text('D-PAD'), findsOneWidget);

    // Toggle to 1:1 Relative Drag mode
    await tester.tap(find.text('D-PAD'));
    await tester.pump();

    expect(find.text('1:1 DRAG'), findsOneWidget);
    expect(find.text('1:1 RELATIVE DRAG ZONE'), findsOneWidget);
  });
}
