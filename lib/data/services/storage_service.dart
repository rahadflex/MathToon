import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../models/app_models.dart';

final isarProvider = Provider<Isar>((ref) => throw StateError('Isar not initialized'));

class StorageService {
  StorageService(this.db);
  final Isar db;

  Future<List<VideoRecord>> videos() => db.videoRecords.where().sortByCreatedAtDesc().findAll();
  Future<List<TopicRecord>> topics() => db.topicRecords.where().findAll();
  Future<List<QueueRecord>> queue() => db.queueRecords.where().sortByScheduledAt().findAll();

  Future<void> addQueue(String topic) async {
    final item = QueueRecord()
      ..topic = topic
      ..status = 'Waiting'
      ..scheduledAt = DateTime.now();
    await db.writeTxn(() => db.queueRecords.put(item));
  }

  Future<void> addDraft(String topic, String title, String description, String tags) async {
    final item = VideoRecord()
      ..topic = topic
      ..title = title
      ..description = description
      ..tags = tags
      ..status = 'Draft';
    await db.writeTxn(() => db.videoRecords.put(item));
  }

  Future<void> markTopicComplete(String topic) async {
    final record = await db.topicRecords.filter().topicEqualTo(topic).findFirst();
    if (record != null) {
      record.completed = true;
      await db.writeTxn(() => db.topicRecords.put(record));
    }
  }
}
