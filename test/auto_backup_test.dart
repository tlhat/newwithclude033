import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:haneen_kids_vod/haneen_kids_exports.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeGateway implements GoogleSignInGateway {
  @override
  Future<GoogleIdentity?> signIn() async => const GoogleIdentity(
      email: 'mum@example.com',
      displayName: 'Mum',
      id: '1',
      authHeaders: {'Authorization': 'Bearer t'});
  @override
  Future<GoogleIdentity?> signInSilently() => signIn();
  @override
  Future<void> signOut() async {}
}

/// Counts Drive uploads; optionally fails them once.
class _CountingDrive {
  int uploads = 0;
  bool failNextUpload = false;
  late final MockClient client = MockClient((req) async {
    if (req.method == 'GET' && req.url.queryParameters['alt'] == 'media') {
      return http.Response.bytes(utf8.encode('{}'), 200);
    }
    if (req.method == 'GET') {
      return http.Response(jsonEncode({'files': []}), 200);
    }
    if (failNextUpload) {
      failNextUpload = false;
      return http.Response('boom', 500);
    }
    uploads++;
    return http.Response('{}', 200);
  });
}

Future<AppStateManager> _freshManager({String? linkedEmail}) async {
  SharedPreferences.setMockInitialValues({
    if (linkedEmail != null) 'linked_google_email': linkedEmail,
  });
  final a = AppStateManager(await SharedPreferences.getInstance());
  await a.completeOneTimeInitialSetup(
      childName: 'سلمى',
      childAge: '5',
      dailyTimeLimit: 30,
      parentPasscode6Digits: '482917',
      gender: 'girl');
  return a;
}

void main() {
  AppStateManager.autoBackupDebounce = const Duration(milliseconds: 100);
  AppStateManager.autoBackupMinInterval = const Duration(milliseconds: 250);

  test('progress changes coalesce into one quiet Drive upload', () async {
    final drive = _CountingDrive();
    GoogleAccountService.instance =
        GoogleAccountService(gateway: _FakeGateway(), client: drive.client);
    final a = await _freshManager();
    // Link Google once (this is the one intentional manual upload).
    expect(await a.backupToGoogleNow(), isNull);
    expect(drive.uploads, 1);

    // A burst of changes settles into exactly one auto upload.
    await a.claimDailyStreak();
    await a.sendParentEmailAlert(subject: 'a', bodyMessage: 'b');
    await a.sendParentEmailAlert(subject: 'c', bodyMessage: 'd');
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(drive.uploads, 1, reason: 'debounce window has not elapsed yet');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(drive.uploads, 2);
  });

  test('no auto backup without a linked Google account', () async {
    final drive = _CountingDrive();
    GoogleAccountService.instance =
        GoogleAccountService(gateway: _FakeGateway(), client: drive.client);
    final a = await _freshManager();
    await a.claimDailyStreak();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(drive.uploads, 0);
  });

  test('restored state is not uploaded straight back', () async {
    final drive = _CountingDrive();
    GoogleAccountService.instance =
        GoogleAccountService(gateway: _FakeGateway(), client: drive.client);
    final a = await _freshManager();
    expect(await a.backupToGoogleNow(), isNull);
    final int before = drive.uploads;

    final String backup = a.exportBackupJson();
    final b = AppStateManager(await SharedPreferences.getInstance());
    expect(await b.restoreFromBackupJson(backup), isNull);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(drive.uploads, before,
        reason: 'restore must not trigger an auto backup');
  });

  test('a failed upload is swallowed and retried on the next change', () async {
    final drive = _CountingDrive();
    GoogleAccountService.instance =
        GoogleAccountService(gateway: _FakeGateway(), client: drive.client);
    final a = await _freshManager();
    expect(await a.backupToGoogleNow(), isNull);
    expect(drive.uploads, 1);

    drive.failNextUpload = true;
    await a.claimDailyStreak();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(drive.uploads, 1, reason: 'failed upload does not count, no crash');

    await a.sendParentEmailAlert(subject: 'a', bodyMessage: 'b');
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(drive.uploads, 2, reason: 'next change retries the backup');
  });
}
