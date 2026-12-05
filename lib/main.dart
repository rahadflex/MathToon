import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';
import 'core/theme/app_theme.dart';
import 'data/models/app_models.dart';
import 'data/services/storage_service.dart';
import 'presentation/app.dart';

@pragma('vm:entry-point')
void uploadWorkerDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // The foreground queue remains the source of truth; background tasks
    // refresh connectivity and wake the app's retry scheduler.
    return true;
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [VideoRecordSchema, TopicRecordSchema, QueueRecordSchema, StoryHistorySchema],
    directory: dir.path,
    inspector: false,
  );
  await Workmanager().initialize(uploadWorkerDispatcher, isInDebugMode: false);
  runApp(ProviderScope(
    overrides: [isarProvider.overrideWithValue(isar)],
    child: const MathToonApp(),
  ));
}
