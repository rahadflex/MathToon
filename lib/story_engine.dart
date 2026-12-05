import 'dart:math';

import 'data/topics.dart';
import 'models.dart';

class Scene {
  const Scene({required this.title, required this.formula, required this.body});

  final String title;
  final String formula;
  final String body;

  String get outlineLine => '$title: $formula';
}

/// Builds a randomised scene outline for a topic. Runs fully offline.
class StoryEngine {
  StoryEngine([Random? random]) : _random = random ?? Random();

  final Random _random;

  static const List<String> _hooks = [
    'Ready to understand {topic} in minutes?',
    'Here is the one idea behind {topic}.',
    'Stuck on {topic}? Watch this.',
    'Let us make {topic} simple.',
  ];

  static const List<String> _titles = [
    'Key formula',
    'The rule',
    'Look closely',
    'Remember this',
    'Step by step',
    'Think of it like this',
    'Why it works',
    'Use it here',
    'Core idea',
    'Pattern',
  ];

  static const List<String> _explainers = [
    'Memorise this and practise it a few times.',
    'Every symbol here has a meaning. Learn each one.',
    'Write it down and say it out loud.',
    'This is the tool you will use again and again.',
    'Check the units and signs every time.',
  ];

  String _pick(List<String> options) => options[_random.nextInt(options.length)];

  List<Scene> build({
    required Subject subject,
    required String topic,
    required int durationSeconds,
  }) {
    final info = findTopic(subject, topic) ?? genericInfo[subject]!;
    final name = topic.trim().isEmpty ? subject.label : topic.trim();
    final target = (durationSeconds / 20).round().clamp(9, 15).toInt();

    final titles = List<String>.from(_titles)..shuffle(_random);

    final scenes = <Scene>[
      Scene(
        title: name,
        formula: info.formulas.first,
        body: _pick(_hooks).replaceAll('{topic}', name),
      ),
      Scene(
        title: 'What is it?',
        formula: info.formulas.first,
        body: info.definition,
      ),
    ];

    var i = 0;
    while (scenes.length < target - 3) {
      scenes.add(Scene(
        title: titles[i % titles.length],
        formula: info.formulas[i % info.formulas.length],
        body: _pick(_explainers),
      ));
      i++;
    }

    scenes.add(Scene(
      title: 'Worked example',
      formula: info.formulas.last,
      body: info.example,
    ));
    scenes.add(Scene(
      title: 'Common mistake',
      formula: info.formulas.first,
      body: info.mistake,
    ));
    scenes.add(Scene(
      title: 'Recap',
      formula: info.formulas.first,
      body: 'That is $name. Practise one problem now.',
    ));
    return scenes;
  }
}
