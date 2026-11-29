import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haneen_kids_vod/haneen_kids_exports.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('privacy policy screen lists the main sections', (tester) async {
    tester.view.physicalSize = const Size(800, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: PrivacyPolicyScreen()));
    expect(find.text('سياسة الخصوصية'), findsOneWidget);
    expect(find.text('ما لا نفعله'), findsOneWidget);
    // Every section has a title and text.
    for (final s in PrivacyPolicyScreen.sections) {
      expect(s.length, 2);
      expect(s[1].trim().isNotEmpty, true);
    }
  });

  testWidgets('privacy policy renders on a small phone without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: PrivacyPolicyScreen()));
    await tester.pumpAndSettle();
    final Finder scrollable = find.byType(Scrollable).first;
    final Finder backupTitle = find.text('النسخة الاحتياطية على جوجل');
    await tester.scrollUntilVisible(backupTitle, 300, scrollable: scrollable);
    expect(backupTitle, findsOneWidget);
    expect(tester.takeException(), isNull);
    final Finder contact = find.text('التواصل');
    await tester.scrollUntilVisible(contact, 300, scrollable: scrollable);
    expect(contact, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the privacy text describes the Drive backup and no app server', () {
    final List<List<String>> sections = PrivacyPolicyScreen.sections;
    final List<String> titles = sections.map((s) => s[0]).toList();
    expect(titles, contains('النسخة الاحتياطية على جوجل'));
    final String backup =
        sections.firstWhere((s) => s[0] == 'النسخة الاحتياطية على جوجل')[1];
    expect(backup.contains('Google Drive'), isTrue);
    expect(backup.contains('سيرفر'), isTrue);
    expect(backup.contains('بتتحدّث'), isTrue,
        reason: 'the backup is described as automatic');
    final String data = sections.firstWhere((s) => s[0] == 'ما البيانات التي نحفظها')[1];
    expect(data.contains('خادم المزامنة'), isFalse,
        reason: 'there is no app sync server to claim');
  });

  testWidgets('card without a logged in account shows only the button',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final app = AppStateManager(await SharedPreferences.getInstance());
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: SafetyPrivacyCard(appState: app)),
    ));
    expect(find.textContaining('123456'), findsNothing);
    expect(find.text('سياسة الخصوصية وحماية بيانات الأطفال'), findsOneWidget);
    await tester.tap(find.text('سياسة الخصوصية وحماية بيانات الأطفال'));
    await tester.pumpAndSettle();
    expect(find.text('سياسة الخصوصية'), findsOneWidget);
  });
}
