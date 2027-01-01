import 'package:balkan_radio/l10n/app_localizations.dart';
import 'package:balkan_radio/services/update_service.dart';
import 'package:balkan_radio/ui/update_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// The update prompt must never be a dead end.
///
/// A user without the "install unknown apps" permission clicked "Download"
/// and NOTHING happened: no download, no error, no way forward. The permission
/// was never requested and the reason was never shown. These tests pin the
/// fix.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const update = AppUpdate(
    versionName: '9.9.9',
    versionCode: 99,
    apkUrl: 'http://x/BalkanRadio-9.9.9.apk',
  );

  /// Installs a platform-channel mock and returns the recorded calls.
  List<MethodCall> mockPlatform({
    bool canInstall = true,
    bool installSucceeds = true,
    bool downloadFails = false,
  }) {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('balkan_radio/update'),
      (call) async {
        calls.add(call);
        switch (call.method) {
          case 'canRequestPackageInstalls':
            return canInstall;
          case 'requestInstallPermission':
            return true;
          case 'enqueueDownload':
            return 1;
          case 'downloadStatus':
            if (downloadFails) return <String, dynamic>{'state': 'failed'};
            return <String, dynamic>{
              'state': 'ok',
              'path': '/sdcard/Download/BalkanRadio-9.9.9.apk',
              'progress': 100,
            };
          case 'installApk':
            return installSucceeds;
          default:
            return null;
        }
      },
    );
    return calls;
  }

  Future<UpdateService> pumpDialog(
    WidgetTester tester, {
    required AppUpdate update,
  }) async {
    final service = UpdateService();
    await tester.pumpWidget(
      ChangeNotifierProvider<UpdateService>.value(
        value: service,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showUpdateDialog(context, service),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    service.available = update;
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return service;
  }

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('balkan_radio/update'),
      null,
    );
  });

  testWidgets('without the install permission the user is told what to do',
      (tester) async {
    final calls = mockPlatform(canInstall: false);
    await pumpDialog(tester, update: update);

    expect(find.text('Download'), findsOneWidget);
    await tester.tap(find.text('Download'));
    // The permission check and the request are async.
    await tester.pumpAndSettle();

    // The dialog must say WHY nothing happened.
    expect(
      find.textContaining('Allow Balkan Radio to install apps'),
      findsWidgets,
      reason: 'the missing install permission is never explained',
    );
    // The system settings were actually opened.
    expect(
      calls.map((c) => c.method),
      contains('requestInstallPermission'),
      reason: 'the install permission was never requested',
    );
    // And nothing was downloaded behind the user's back.
    expect(
      calls.map((c) => c.method),
      isNot(contains('enqueueDownload')),
      reason: 'the download started without the permission',
    );
  });

  testWidgets('the download starts by itself when the user comes back',
      (tester) async {
    final calls = mockPlatform(canInstall: false);
    final service = await pumpDialog(tester, update: update);

    await tester.tap(find.text('Download'));
    await tester.pumpAndSettle();
    expect(service.permissionMissing, isTrue);

    // The user granted the permission in the system settings and came back.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('balkan_radio/update'),
      (call) async {
        calls.add(call);
        if (call.method == 'canRequestPackageInstalls') return true;
        if (call.method == 'enqueueDownload') return 1;
        if (call.method == 'downloadStatus') {
          return <String, dynamic>{
            'state': 'ok',
            'path': '/sdcard/Download/BalkanRadio-9.9.9.apk',
            'progress': 100,
          };
        }
        return null;
      },
    );
    service.didChangeAppLifecycleState(AppLifecycleState.resumed);
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(
      calls.map((c) => c.method),
      contains('enqueueDownload'),
      reason: 'the download did not continue after the permission was granted',
    );
  });

  testWidgets('a failed install is reported instead of failing silently',
      (tester) async {
    mockPlatform(installSucceeds: false);
    await pumpDialog(tester, update: update);

    // Get to the "ready to install" state: the download is polled by a timer,
    // so the dialog needs a few frames.
    await tester.tap(find.text('Download'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Install'), findsOneWidget);

    await tester.tap(find.text('Install'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.textContaining('The installer did not open'),
      findsOneWidget,
      reason: 'a failed install must be reported',
    );
  });

  testWidgets('a download that breaks off says so and can be tried again',
      (tester) async {
    mockPlatform(downloadFails: true);
    await pumpDialog(tester, update: update);

    await tester.tap(find.text('Download'));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(find.text('The download did not finish. Try again.'), findsOneWidget);
    expect(find.text('Download'), findsOneWidget);
  });
}
