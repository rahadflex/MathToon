import 'package:flutter_test/flutter_test.dart';
import 'package:mathtoon/models.dart';
import 'package:mathtoon/story_engine.dart';

void main() {
  test('story engine builds between 9 and 15 scenes', () {
    final engine = StoryEngine();
    for (final d in [180, 240, 300]) {
      final scenes = engine.build(
        subject: Subject.physics,
        topic: 'Equations of Motion',
        durationSeconds: d,
      );
      expect(scenes.length, inInclusiveRange(9, 15));
    }
  });

  test('unknown topics fall back to generic content', () {
    final scenes = StoryEngine().build(
      subject: Subject.chemistry,
      topic: 'Something unusual',
      durationSeconds: 180,
    );
    expect(scenes, isNotEmpty);
  });
}
