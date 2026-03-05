import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:logic_shift_mvp_local_save_fixed/main.dart';

void main() {
  testWidgets('home page loads the quiz launcher', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const LogicShiftApp());
    await tester.pumpAndSettle();

    expect(find.text('LOGIC SHIFT'), findsOneWidget);
    expect(find.text('出題モード'), findsOneWidget);
    expect(find.text('長文ケースチャレンジ'), findsOneWidget);
  });
}
