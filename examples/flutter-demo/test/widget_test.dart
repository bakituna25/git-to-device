import 'package:flutter_test/flutter_test.dart';
import 'package:g2d_flutter_demo/build_info.dart';
import 'package:g2d_flutter_demo/counter_store.dart';
import 'package:g2d_flutter_demo/main.dart';
import 'package:g2d_flutter_demo/release_marker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const fakeSha = '0123456789abcdef0123456789abcdef01234567';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    PackageInfo.setMockInitialValues(
      appName: 'G2D Demo',
      packageName: 'dev.g2d.demo',
      version: '0.1.0',
      buildNumber: '1042',
      buildSignature: '',
    );
  });

  test('shortSha shortens only full SHAs', () {
    expect(shortSha(fakeSha), '0123456');
    expect(shortSha(unknownCommit), unknownCommit);
  });

  test('local test builds have no injected commit', () {
    expect(commitSha, unknownCommit);
  });

  test('counter persists across store instances', () async {
    final first = CounterStore(SharedPreferencesAsync());
    expect(await first.read(), 0);
    await first.increment();
    await first.increment();
    final second = CounterStore(SharedPreferencesAsync());
    expect(await second.read(), 2);
  });

  testWidgets('shows version, build number, commit, marker and counter', (
    tester,
  ) async {
    final store = CounterStore(SharedPreferencesAsync());
    await tester.pumpWidget(DemoApp(store: store, sha: fakeSha));
    await tester.pumpAndSettle();

    expect(find.text('Build $releaseMarkerLabel'), findsOneWidget);
    expect(find.text('0.1.0'), findsOneWidget);
    expect(find.text('1042'), findsOneWidget);
    expect(find.text('0123456'), findsOneWidget);

    await tester.tap(find.text('Full'));
    await tester.pumpAndSettle();
    expect(find.text(fakeSha), findsOneWidget);

    expect(find.text('0'), findsOneWidget);
    await tester.tap(find.byKey(const Key('increment')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(await store.read(), 1);
  });
}
