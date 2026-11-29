import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:haneen_kids_vod/haneen_kids_exports.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeGateway implements GoogleSignInGateway {
  /// The Google account this phone signs in with. Tests switch it to a
  /// different address to prove the family export is never uploaded there.
  String email = 'mum@example.com';
  @override
  Future<GoogleIdentity?> signIn() async => GoogleIdentity(
      email: email,
      displayName: 'Mum',
      id: '1',
      authHeaders: const {'Authorization': 'Bearer t'});
  @override
  Future<GoogleIdentity?> signInSilently() => signIn();
  @override
  Future<void> signOut() async {}
}

/// Counts Drive uploads; optionally fails them once.
class _CountingDrive {
  int uploads = 0;
  int downloads = 0;
  bool failNextUpload = false;
  late final MockClient client = MockClient((req) async {
    if (req.method == 'GET' && req.url.queryParameters['alt'] == 'media') {
      downloads++;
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
  test('a different Google account on the phone never receives the export',
      () async {
    final drive = _CountingDrive();
    final gw = _FakeGateway();
    GoogleAccountService.instance =
        GoogleAccountService(gateway: gw, client: drive.client);
    final a = await _freshManager();
    expect(await a.backupToGoogleNow(), isNull);
    expect(drive.uploads, 1, reason: 'first link uploads to the linked account');
    expect(a.linkedGoogleEmail, 'mum@example.com');

    // The phone now signs in with another Google account.
    gw.email = 'dad@example.com';
    await a.claimDailyStreak();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(drive.uploads, 1,
        reason: 'a mismatched account must never get the family export');
    expect(a.linkedGoogleEmail, 'mum@example.com',
        reason: 'a mismatched account must not take over the link');

    // Back on the linked account, quiet backup works again.
    gw.email = 'mum@example.com';
    await a.sendParentEmailAlert(subject: 'a', bodyMessage: 'b');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(drive.uploads, 2);
  });

  test('manual backup refuses a different signed-in Google account', () async {
    final drive = _CountingDrive();
    final gw = _FakeGateway();
    GoogleAccountService.instance =
        GoogleAccountService(gateway: gw, client: drive.client);
    final a = await _freshManager();
    expect(await a.backupToGoogleNow(), isNull);
    expect(drive.uploads, 1);

    gw.email = 'dad@example.com';
    expect(await a.backupToGoogleNow(), isNotNull,
        reason: 'parent sees an Arabic message, no upload happens');
    expect(drive.uploads, 1);
    expect(a.linkedGoogleEmail, 'mum@example.com');
  });

  test('restore refuses a different signed-in Google account', () async {
    final drive = _CountingDrive();
    final gw = _FakeGateway();
    GoogleAccountService.instance =
        GoogleAccountService(gateway: gw, client: drive.client);
    final a = await _freshManager(linkedEmail: 'mum@example.com');

    gw.email = 'dad@example.com';
    expect(await a.signInWithGoogleAndRestore(), isNotNull);
    expect(drive.downloads, 0,
        reason: 'another account\'s backup is never read or restored');
    expect(a.currentAccount?.activeChild.name, 'سلمى',
        reason: 'the family on this phone is left untouched');
  });

  test('the launch gate refuses a different Google account', () async {
    final drive = _CountingDrive();
    final gw = _FakeGateway();
    GoogleAccountService.instance =
        GoogleAccountService(gateway: gw, client: drive.client);
    final a = await _freshManager(linkedEmail: 'mum@example.com');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final int uploadsBefore = drive.uploads;

    gw.email = 'dad@example.com';
    expect(await a.googleGateSignIn(), isNotNull);
    expect(drive.uploads, uploadsBefore,
        reason: 'the gate must not upload to the other account');
    expect(drive.downloads, 0);
    expect(a.linkedGoogleEmail, 'mum@example.com');
  });

  test('the linked account still matches regardless of letter case', () async {
    final drive = _CountingDrive();
    final gw = _FakeGateway();
    GoogleAccountService.instance =
        GoogleAccountService(gateway: gw, client: drive.client);
    final a = await _freshManager(linkedEmail: 'mum@example.com');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final int uploadsBefore = drive.uploads;

    gw.email = 'MUM@Example.com';
    await a.claimDailyStreak();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(drive.uploads, greaterThan(uploadsBefore),
        reason: 'same account, different case, still uploads');
  });
}
