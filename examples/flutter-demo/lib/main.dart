import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'build_info.dart';
import 'counter_store.dart';
import 'release_marker.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(DemoApp(store: CounterStore(SharedPreferencesAsync())));
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key, required this.store, this.sha = commitSha});

  final CounterStore store;
  final String sha;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'G2D Demo',
      theme: ThemeData(colorSchemeSeed: releaseMarkerColor),
      home: DemoHome(store: store, sha: sha),
    );
  }
}

class DemoHome extends StatefulWidget {
  const DemoHome({super.key, required this.store, required this.sha});

  final CounterStore store;
  final String sha;

  @override
  State<DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<DemoHome> {
  PackageInfo? _info;
  int? _counter;
  bool _showFullSha = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final info = await PackageInfo.fromPlatform();
    final counter = await widget.store.read();
    if (!mounted) return;
    setState(() {
      _info = info;
      _counter = counter;
    });
  }

  Future<void> _increment() async {
    final next = await widget.store.increment();
    if (!mounted) return;
    setState(() => _counter = next);
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    return Scaffold(
      appBar: AppBar(title: const Text('Git-to-Device demo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            key: const Key('release-marker'),
            padding: const EdgeInsets.all(24),
            color: releaseMarkerColor,
            alignment: Alignment.center,
            child: Text(
              'Build $releaseMarkerLabel',
              style: const TextStyle(fontSize: 32, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Version'),
            trailing: Text(info?.version ?? '…', key: const Key('version')),
          ),
          ListTile(
            title: const Text('Android build number'),
            trailing: Text(
              info?.buildNumber ?? '…',
              key: const Key('build-number'),
            ),
          ),
          ListTile(
            title: const Text('Commit'),
            subtitle: SelectableText(
              _showFullSha ? widget.sha : shortSha(widget.sha),
              key: const Key('commit'),
            ),
            trailing: TextButton(
              onPressed: () => setState(() => _showFullSha = !_showFullSha),
              child: Text(_showFullSha ? 'Short' : 'Full'),
            ),
          ),
          ListTile(
            title: const Text('Persistent counter'),
            subtitle: const Text('Stored on the device; survives updates.'),
            trailing: Text(
              _counter?.toString() ?? '…',
              key: const Key('counter'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('increment'),
            onPressed: _counter == null ? null : _increment,
            child: const Text('Increment counter'),
          ),
        ],
      ),
    );
  }
}
