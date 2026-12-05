
import 'dart:convert';
import 'dart:math';
import 'package:isar/isar.dart';
import '../../data/models/app_models.dart';

class StoryResult {
  const StoryResult({
    required this.world,
    required this.villain,
    required this.genre,
    required this.twist,
    required this.scenes,
    required this.title,
    required this.description,
    required this.tags,
    required this.thumbnailText,
  });

  final String world, villain, genre, twist, title, description, tags, thumbnailText;
  final List<String> scenes;

  Map<String, dynamic> toJson() => {
        'world': world,
        'villain': villain,
        'genre': genre,
        'twist': twist,
        'scenes': scenes,
        'title': title,
        'description': description,
        'tags': tags.split(',').map((e) => e.trim()).toList(),
        'thumbnail_text': thumbnailText,
      };

  String encode() => jsonEncode(toJson());
}

class StoryEngine {
  StoryEngine(this.db);

  final Isar db;
  final Random _random = Random.secure();

  static const worlds = [
    'Desert',
    'Space',
    'Underwater',
    'Jungle',
    'City',
    'Volcano',
    'Ice World',
    'Magic Castle',
    'Laboratory',
    'Candy World'
  ];

  static const villains = [
    'Minus Monster',
    'Zero Ghost',
    'Question Thief',
    'Division Demon',
    'Confusion Cloud'
  ];

  static const genres = [
    'Rescue',
    'Race',
    'Mystery',
    'Building',
    'Magic',
    'Treasure Hunt',
    'Time Travel',
    'Escape',
    'Battle',
    'Detective'
  ];

  static const twists = [
    'Hero loses power',
    'Friend betrays',
    'Formula splits',
    'Time runs out',
    'Villain becomes friend'
  ];

  Future<StoryResult> generate(String topic, {int seconds = 210}) async {
    final recent = await db.storyHistorys
        .where()
        .sortByCreatedAtDesc()
        .limit(10)
        .findAll();

    final used = recent.map((e) => e.combination).toSet();

    String world = '';
    String villain = '';
    String genre = '';
    String twist = '';
    String key = '';

    for (var attempt = 0; attempt < 500; attempt++) {
      world = worlds[_random.nextInt(worlds.length)];
      villain = villains[_random.nextInt(villains.length)];
      genre = genres[_random.nextInt(genres.length)];
      twist = twists[_random.nextInt(twists.length)];

      key = '$world|$villain|$genre|$twist';

      if (!used.contains(key)) break;
    }

    final history = StoryHistory()
      ..combination = key
      ..createdAt = DateTime.now();

    await db.writeTxn(() => db.storyHistorys.put(history));

    final scenes = <String>[
      'HOOK: A math mystery appears: $topic. The hero must solve it before time runs out.',
      'CONFLICT: The $villain blocks the path in $world.',
      'CLUE: The hero discovers the numbers hidden in the environment.',
      'JOURNEY: The hero separates the problem into small visual steps.',
      'CHALLENGE: The villain changes the rules and creates a new obstacle.',
      'TWIST: $twist. The hero finds an unexpected way forward.',
      'REVEAL: The complete solution appears clearly: $topic.',
      'CTA: The hero celebrates and invites viewers to subscribe.',
    ];

    return StoryResult(
      world: world,
      villain: villain,
      genre: genre,
      twist: twist,
      scenes: scenes,
      title: 'MathToon Story: $topic | $world Adventure',
      description: 'Learn $topic through a silent stickman math adventure.\n\n'
          '00:00 The mystery\n01:00 The challenge\n02:00 Step-by-step solution\n'
          'Subscribe for more math stories!\n#MathToon #MathStory #Math',
      tags: 'math,math story,stickman,education,learning,$topic,animation',
      thumbnailText: topic,
    );
  }
}
