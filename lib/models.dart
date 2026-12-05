enum Subject {
  mathematics('Mathematics'),
  physics('Physics'),
  chemistry('Chemistry');

  const Subject(this.label);
  final String label;
}

enum VideoFormat {
  vertical('Vertical 9:16', 720, 1280),
  landscape('Landscape 16:9', 1280, 720);

  const VideoFormat(this.label, this.width, this.height);
  final String label;
  final int width;
  final int height;
}

class VideoProject {
  const VideoProject({
    required this.id,
    required this.title,
    required this.subject,
    required this.topic,
    required this.durationSeconds,
    required this.format,
    required this.filePath,
    required this.createdAt,
    required this.outline,
  });

  final String id;
  final String title;
  final Subject subject;
  final String topic;
  final int durationSeconds;
  final VideoFormat format;
  final String filePath;
  final DateTime createdAt;
  final List<String> outline;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject.name,
        'topic': topic,
        'durationSeconds': durationSeconds,
        'format': format.name,
        'filePath': filePath,
        'createdAt': createdAt.toIso8601String(),
        'outline': outline,
      };

  factory VideoProject.fromJson(Map<String, dynamic> json) => VideoProject(
        id: json['id'] as String,
        title: json['title'] as String,
        subject: Subject.values.byName(json['subject'] as String),
        topic: json['topic'] as String,
        durationSeconds: json['durationSeconds'] as int,
        format: VideoFormat.values.byName(json['format'] as String),
        filePath: json['filePath'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        outline:
            (json['outline'] as List<dynamic>).map((e) => e.toString()).toList(),
      );
}
