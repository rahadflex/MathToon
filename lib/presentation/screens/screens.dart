import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isar/isar.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/app_models.dart';
import '../../data/services/storage_service.dart';
import '../../data/services/secret_service.dart';
import '../../data/services/video_render_service.dart';
import '../../domain/engine/story_engine.dart';
import '../../domain/engine/topic_engine.dart';

final storageProvider = Provider<StorageService>((ref) => StorageService(ref.watch(isarProvider)));

class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
    children: [Text(title, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 18), ...children]);
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => FutureBuilder<List<VideoRecord>>(
    future: ref.watch(storageProvider).videos(),
    builder: (context, snapshot) {
      final videos = snapshot.data ?? [];
      return PageFrame(title: 'MathToon Science Studio', children: [
        const Text('Your silent math, physics and chemistry story workspace', style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _stat('Total Videos', '${videos.length}')),
          const SizedBox(width: 10), Expanded(child: _stat('Today Uploads', '0 / 5')),
        ]),
        const SizedBox(height: 10),
        _stat('Weekly Views', 'Analytics appear after YouTube is connected'),
        const SizedBox(height: 20),
        ElevatedButton.icon(onPressed: () => context.go('/create'),
          icon: const Icon(Icons.add), label: const Text('Generate Video')),
        OutlinedButton.icon(onPressed: () => context.go('/topics'),
          icon: const Icon(Icons.topic_outlined), label: const Text('Explore Topics')),
        const SizedBox(height: 20),
        Text('Recent Videos', style: Theme.of(context).textTheme.titleLarge),
        if (videos.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(20),
          child: Text('No videos yet. Create your first science story.'))),
        ...videos.take(5).map((v) => Card(child: ListTile(
          leading: const Icon(Icons.movie_creation_outlined, color: AppColors.primary),
          title: Text(v.title), subtitle: Text('${v.topic} • ${v.status}')))),
      ]);
    });
}

Widget _stat(String label, String value) => Card(child: Padding(
  padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
  children: [Text(label, style: const TextStyle(color: AppColors.muted)),
    const SizedBox(height: 8), Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))])));

class CreateScreen extends ConsumerStatefulWidget {
  const CreateScreen({super.key});
  @override
  ConsumerState<CreateScreen> createState() => _CreateScreenState();
}
class _CreateScreenState extends ConsumerState<CreateScreen> {
  final _topic = TextEditingController(text: '1+1=2');
  final _duration = TextEditingController(text: '210');
  bool _vertical = true;
  String _subject = 'Mathematics';
  bool _busy = false;
  String _status = 'Ready to create';
  @override
  void dispose() { _topic.dispose(); _duration.dispose(); super.dispose(); }

  Future<void> _generate() async {
    final topic = _topic.text.trim();
    final seconds = int.tryParse(_duration.text) ?? 210;
    if (topic.isEmpty || seconds < 180 || seconds > 300) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a topic and a duration from 180 to 300 seconds.')));
      return;
    }
    setState(() { _busy = true; _status = 'Creating story...'; });
    try {
      final db = ref.read(isarProvider);
      final story = await StoryEngine(db).generate(topic, seconds: seconds, subject: _subject);
      setState(() => _status = 'Story created. Rendering video...');
      final path = await VideoRenderService().render(topic: topic, durationSeconds: seconds,
        vertical: _vertical, musicPath: '', musicVolume: 70);
      final record = VideoRecord()..topic = topic..title = story.title
        ..description = story.description..tags = story.tags..videoPath = path..status = 'Draft';
      await db.writeTxn(() => db.videoRecords.put(record));
      if (mounted) {
        setState(() => _status = 'Video ready: ${File(path).uri.pathSegments.last}');
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Video rendered and saved as a draft.')));
      }
    } catch (e) {
      if (mounted) setState(() => _status = 'Could not generate video: $e');
    } finally { if (mounted) setState(() => _busy = false); }
  }

  @override
  Widget build(BuildContext context) => PageFrame(title: 'Create a Science Story', children: [
    const Text('Subject', style: TextStyle(fontWeight: FontWeight.bold)),
    DropdownButtonFormField<String>(value: _subject, decoration: const InputDecoration(),
      items: TopicEngine.subjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      onChanged: (value) { if (value != null) setState(() { _subject = value; }); }),
    const SizedBox(height: 16),
    const Text('Topic', style: TextStyle(fontWeight: FontWeight.bold)),
    TextField(controller: _topic, decoration: const InputDecoration(hintText: 'Example: F = ma, H₂O, or 1+1=2')),
    const SizedBox(height: 16),
    const Text('Video duration (seconds)', style: TextStyle(fontWeight: FontWeight.bold)),
    TextField(controller: _duration, keyboardType: TextInputType.number,
      decoration: const InputDecoration(helperText: 'Choose 180–300 seconds')),
    const SizedBox(height: 16),
    const Text('Output format', style: TextStyle(fontWeight: FontWeight.bold)),
    SegmentedButton<bool>(segments: const [
      ButtonSegment(value: true, label: Text('Shorts 9:16')),
      ButtonSegment(value: false, label: Text('Long 16:9')),
    ], selected: {_vertical}, onSelectionChanged: (v) => setState(() => _vertical = v.first)),
    const SizedBox(height: 20),
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(_status))),
    ElevatedButton(onPressed: _busy ? null : _generate,
      child: Text(_busy ? 'Generating...' : 'Generate Video')),
    const Text('Rendering uses local FFmpeg. Internet is not required for this basic render.',
      style: TextStyle(color: AppColors.muted)),
  ]);
}

class TopicsScreen extends ConsumerStatefulWidget {
  const TopicsScreen({super.key});
  @override
  ConsumerState<TopicsScreen> createState() => _TopicsScreenState();
}
class _TopicsScreenState extends ConsumerState<TopicsScreen> {
  final _search = TextEditingController();
  String _subject = 'Mathematics';
  @override
  Widget build(BuildContext context) => PageFrame(title: 'Topics Library', children: [
    DropdownButtonFormField<String>(value: _subject, decoration: const InputDecoration(labelText: 'Subject'),
      items: TopicEngine.subjects.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
      onChanged: (v) { if (v != null) setState(() => _subject = v); }),
    const SizedBox(height: 12),
    TextField(controller: _search, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search topics'),
      onChanged: (_) => setState(() {})),
    ...TopicEngine.groupsFor(_subject).map((g) {
      final items = g.items.where((e) => e.toLowerCase().contains(_search.text.toLowerCase())).toList();
      if (items.isEmpty) return const SizedBox.shrink();
      return Card(child: ExpansionTile(title: Text(g.name), subtitle: Text('${items.length} topics'),
        children: items.map((topic) => ListTile(title: Text(topic),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go('/create?topic=${Uri.encodeComponent(topic)}'))).toList()));
    }),
    OutlinedButton.icon(onPressed: () async {
      final c = TextEditingController();
      final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Topic'), content: TextField(controller: c),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Add'))]));
      if (value != null && value.isNotEmpty) {
        final item = TopicRecord()..category = 'Custom'..topic = value..custom = true;
        await ref.read(isarProvider).writeTxn(() => ref.read(isarProvider).topicRecords.put(item));
        setState(() {});
      }
    }, icon: const Icon(Icons.add), label: const Text('Add Custom Topic')),
  ]);
}

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => FutureBuilder<List<QueueRecord>>(
    future: ref.watch(storageProvider).queue(),
    builder: (context, snapshot) => PageFrame(title: 'Upload Queue', children: [
      if ((snapshot.data ?? []).isEmpty) const Card(child: Padding(
        padding: EdgeInsets.all(20), child: Text('Your upload queue is empty. Videos saved as drafts appear in My Videos.'))),
      ...(snapshot.data ?? []).map((q) => Card(child: ListTile(
        title: Text(q.topic), subtitle: Text('${q.status} • ${q.scheduledAt}'),
        trailing: Text('${q.attempts}/3')))),
      ElevatedButton(onPressed: () => context.go('/videos'), child: const Text('Open My Videos')),
    ]));
}

class VideosScreen extends ConsumerWidget {
  const VideosScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => FutureBuilder<List<VideoRecord>>(
    future: ref.watch(storageProvider).videos(),
    builder: (context, snapshot) => PageFrame(title: 'My Videos', children: [
      ...(snapshot.data ?? []).map((v) => Card(child: ListTile(
        leading: const Icon(Icons.video_file, color: AppColors.primary),
        title: Text(v.title), subtitle: Text('${v.status} • ${v.topic}'),
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(v.videoPath)))))),
    ]));
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(title: 'More', children: [
    _nav(context, 'My Videos', Icons.video_library, '/videos'),
    _nav(context, 'Settings', Icons.settings, '/settings'),
    _nav(context, 'Help & Setup', Icons.help_outline, '/help'),
    const Card(child: ListTile(title: Text('About MathToon'), subtitle: Text('Math Story Studio • Version 1.0.0'))),
  ]);
}
Widget _nav(BuildContext c, String title, IconData icon, String route) =>
  Card(child: ListTile(leading: Icon(icon), title: Text(title), trailing: const Icon(Icons.chevron_right),
    onTap: () => c.go(route)));

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  final _hf = TextEditingController();
  final _client = TextEditingController();
  final _secret = TextEditingController();
  final _redirect = TextEditingController();
  final _api = TextEditingController();
  int _limit = 5;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    const s = SecretService();
    _hf.text = await s.read('hf_token'); _client.text = await s.read('yt_client_id');
    _secret.text = await s.read('yt_client_secret'); _redirect.text = await s.read('yt_redirect');
    _api.text = await s.read('yt_api_key');
    if (mounted) setState(() {});
  }
  Future<void> _save() async {
    const s = SecretService();
    await s.save('hf_token', _hf.text); await s.save('yt_client_id', _client.text);
    await s.save('yt_client_secret', _secret.text); await s.save('yt_redirect', _redirect.text);
    await s.save('yt_api_key', _api.text);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved securely.')));
  }
  @override
  Widget build(BuildContext context) => PageFrame(title: 'Settings', children: [
    _field('Hugging Face Token', _hf, secret: true),
    _field('YouTube API Key', _api, secret: true),
    _field('OAuth Client ID', _client),
    _field('OAuth Client Secret', _secret, secret: true),
    _field('OAuth Redirect URI', _redirect),
    Text('Daily upload limit: $_limit'),
    Slider(value: _limit.toDouble(), min: 1, max: 5, divisions: 4,
      onChanged: (v) => setState(() => _limit = v.round())),
    ElevatedButton(onPressed: _save, child: const Text('Save Settings')),
    OutlinedButton(onPressed: () async {
      await const SecretService().clear();
      for (final c in [_hf,_api,_client,_secret,_redirect]) { c.clear(); }
      if (mounted) setState(() {});
    }, child: const Text('Clear Saved Secrets')),
  ]);
}
Widget _field(String label, TextEditingController controller, {bool secret = false}) =>
  Padding(padding: const EdgeInsets.only(bottom: 12), child: TextField(controller: controller,
    obscureText: secret, decoration: InputDecoration(labelText: label)));

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) => const PageFrame(title: 'Help & Setup', children: [
    Text('Getting Started', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    Text('Choose a mathematics, physics or chemistry topic, set a duration between 3 and 5 minutes, select an aspect ratio, then generate a local draft.'),
    SizedBox(height: 16),
    Text('Connect YouTube', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    Text('Create a Google Cloud project, enable YouTube Data API v3, configure an OAuth client for Android or installed-app use, then enter the client details in Settings. OAuth authorization must be completed before uploads can run.'),
    SizedBox(height: 16),
    Text('Hugging Face', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    Text('Create an access token in your Hugging Face account and store it in Settings. Keep tokens private.'),
    SizedBox(height: 16),
    Text('Storage', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    Text('Rendered MP4 files are stored in app-private documents. Delete drafts when no longer needed to free space.'),
    SizedBox(height: 16),
    Text('Troubleshooting', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    Text('Render failed: check free storage. Upload failed: check internet and OAuth configuration. Login failed: verify redirect URI and OAuth client configuration.'),
  ]);
}
