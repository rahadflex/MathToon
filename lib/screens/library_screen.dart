import 'package:flutter/material.dart';

import '../project_store.dart';
import 'player_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: AnimatedBuilder(
        animation: ProjectStore.instance,
        builder: (context, _) {
          final items = ProjectStore.instance.items;
          if (items.isEmpty) {
            return const Center(child: Text('No videos yet. Create one first.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final p = items[i];
              return ListTile(
                leading: const Icon(Icons.movie),
                title: Text(p.title),
                subtitle: Text(
                    '${p.subject.label} - ${p.durationSeconds} s - ${p.format.label}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => ProjectStore.instance.remove(p),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => PlayerScreen(project: p)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
