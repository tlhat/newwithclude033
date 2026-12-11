import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/features/subscriptions/widgets/parent_subscription_intro.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the parent message shows once and stays remembered',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Widget app() => MaterialApp(
          home: FirstRunParentMessageGate(
            child: Scaffold(body: Text('التطبيق')),
          ),
        );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('👋 أهلاً بيكم في حنين كيدز'), findsOneWidget);
    expect(find.text('شوف الباقات'), findsOneWidget);
    // The message is for the parent: it carries no price and no buy button.
    expect(find.textContaining('جنيه'), findsNothing);
    expect(find.textContaining('اشترك'), findsNothing);

    await tester.tap(find.text('بعدين'));
    await tester.pumpAndSettle();
    expect(find.text('👋 أهلاً بيكم في حنين كيدز'), findsNothing);
    expect(await ParentSubscriptionIntro.hasBeenSeen(), isTrue);

    // A later launch does not show it again.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('👋 أهلاً بيكم في حنين كيدز'), findsNothing);
  });
}
