import 'package:isar/isar.dart';

part 'app_models.g.dart';

@collection
class VideoRecord {
  Id id = Isar.autoIncrement;
  late String title;
  late String topic;
  late String status;
  String description = '';
  String tags = '';
  String videoPath = '';
  String thumbnailPath = '';
  String youtubeId = '';
  int views = 0;
  int likes = 0;
  DateTime createdAt = DateTime.now();
}

@collection
class TopicRecord {
  Id id = Isar.autoIncrement;
  late String category;
  late String topic;
  bool completed = false;
  bool custom = false;
}

@collection
class QueueRecord {
  Id id = Isar.autoIncrement;
  late String topic;
  late String status;
  DateTime scheduledAt = DateTime.now();
  int attempts = 0;
  String error = '';
}

@collection
class StoryHistory {
  Id id = Isar.autoIncrement;
  late String combination;
  DateTime createdAt = DateTime.now();
}
