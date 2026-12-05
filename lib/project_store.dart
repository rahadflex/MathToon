import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'models.dart';

/// Keeps the list of rendered videos in a small JSON file.
class ProjectStore extends ChangeNotifier {
  ProjectStore._();
  static final ProjectStore instance = ProjectStore._();

  final List<VideoProject> _items = [];
  List<VideoProject> get items => List.unmodifiable(_items);

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/projects.json');
  }

  Future<void> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return;
      final data = jsonDecode(await f.readAsString()) as List<dynamic>;
      _items
        ..clear()
        ..addAll(data
            .map((e) => VideoProject.fromJson(e as Map<String, dynamic>)));
      _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notifyListeners();
    } catch (_) {
      // A corrupt index must never stop the app from starting.
    }
  }

  Future<void> _save() async {
    final f = await _file();
    await f.writeAsString(jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  Future<void> add(VideoProject project) async {
    _items.insert(0, project);
    notifyListeners();
    await _save();
  }

  Future<void> remove(VideoProject project) async {
    _items.removeWhere((e) => e.id == project.id);
    notifyListeners();
    try {
      final f = File(project.filePath);
      if (await f.exists()) await f.delete();
    } catch (_) {}
    await _save();
  }
}
