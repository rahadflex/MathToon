import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../data/topics.dart';
import '../models.dart';
import '../project_store.dart';
import '../story_engine.dart';
import '../video_renderer.dart';
import 'player_screen.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final TextEditingController _topic = TextEditingController();
  final StoryEngine _engine = StoryEngine();

  Subject _subject = Subject.mathematics;
  double _duration = 180;
  VideoFormat _format = VideoFormat.vertical;
  List<Scene>? _outline;
  bool _busy = false;
  double _progress = 0;
  String? _error;

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  void _previewOutline() {
    if (_topic.text.trim().isEmpty) {
      _message('Enter a topic first.');
      return;
    }
    setState(() {
      _outline = _engine.build(
        subject: _subject,
        topic: _topic.text,
        durationSeconds: _duration.round(),
      );
    });
  }

  Future<void> _render() async {
    final topic = _topic.text.trim();
    if (topic.isEmpty) {
      _message('Enter a topic first.');
      return;
    }
    setState(() {
      _busy = true;
      _progress = 0;
      _error = null;
    });
    try {
      final scenes = _outline ??
          _engine.build(
            subject: _subject,
            topic: topic,
            durationSeconds: _duration.round(),
          );
      final docs = await getApplicationDocumentsDirectory();
      final videos = Directory('${docs.path}/videos');
      await videos.create(recursive: true);
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final out = '${videos.path}/mathtoon_$id.mp4';

      await VideoRenderer().render(
        scenes: scenes,
        durationSeconds: _duration.round(),
        format: _format,
        outputPath: out,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );

      final project = VideoProject(
        id: id,
        title: topic,
        subject: _subject,
        topic: topic,
        durationSeconds: _duration.round(),
        format: _format,
        filePath: out,
        createdAt: DateTime.now(),
        outline: scenes.map((s) => s.outlineLine).toList(),
      );
      await ProjectStore.instance.add(project);

      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PlayerScreen(project: project)),
      );
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final suggestions = topicLibrary[_subject]!.keys.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('MathToon Studio')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Subject', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<Subject>(
            showSelectedIcon: false,
            segments: Subject.values
                .map((s) => ButtonSegment<Subject>(
                    value: s, label: Text(s.label, overflow: TextOverflow.ellipsis)))
                .toList(),
            selected: {_subject},
            onSelectionChanged: _busy
                ? null
                : (v) => setState(() {
                      _subject = v.first;
                      _outline = null;
                    }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _topic,
            enabled: !_busy,
            decoration: const InputDecoration(
              labelText: 'Topic',
              hintText: 'For example: Quadratic Formula',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => _outline = null,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: suggestions
                .map((t) => ActionChip(
                      label: Text(t),
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                                _topic.text = t;
                                _outline = null;
                              }),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Duration: ${_duration.round()} s (${(_duration / 60).toStringAsFixed(1)} min)',
            style: theme.textTheme.titleMedium,
          ),
          Slider(
            value: _duration,
            min: 180,
            max: 300,
            divisions: 24,
            label: '${_duration.round()} s',
            onChanged: _busy
                ? null
                : (v) => setState(() {
                      _duration = v;
                      _outline = null;
                    }),
          ),
          const SizedBox(height: 8),
          Text('Format', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<VideoFormat>(
            showSelectedIcon: false,
            segments: VideoFormat.values
                .map((f) => ButtonSegment<VideoFormat>(
                    value: f, label: Text(f.label)))
                .toList(),
            selected: {_format},
            onSelectionChanged:
                _busy ? null : (v) => setState(() => _format = v.first),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _busy ? null : _previewOutline,
            icon: const Icon(Icons.list_alt),
            label: const Text('Preview story outline'),
          ),
          if (_outline != null) ...[
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < _outline!.length; i++)
                    ListTile(
                      dense: true,
                      title: Text('${i + 1}. ${_outline![i].title}'),
                      subtitle: Text(_outline![i].formula),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : _render,
            icon: const Icon(Icons.movie_creation),
            label: const Text('Create video'),
          ),
          if (_busy) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(value: _progress == 0 ? null : _progress),
            const SizedBox(height: 8),
            Text('Rendering ${(_progress * 100).round()}%'),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
        ],
      ),
    );
  }
}
