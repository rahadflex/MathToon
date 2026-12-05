
import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class VideoRenderService {
  Future<String> render({
    required String topic,
    required int durationSeconds,
    required bool vertical,
    required String musicPath,
    required int musicVolume,
  }) async {
    if (durationSeconds < 180 || durationSeconds > 300) {
      throw ArgumentError(
        'Video duration must be between 180 and 300 seconds.',
      );
    }

    final dir = await getApplicationDocumentsDirectory();
    final output = p.join(
      dir.path,
      'mathtoon_${DateTime.now().millisecondsSinceEpoch}.mp4',
    );

    final width = vertical ? 1080 : 1920;
    final height = vertical ? 1920 : 1080;

    // Draws a black, formula-led motion graphic.
    // Stickman scene composition will be added in a future release.
    final escaped = topic.replaceAll("'", r"\'").replaceAll(':', r'\:');

    final hasMusic =
        musicPath.isNotEmpty && await File(musicPath).exists();

    final command =
        "-y -f lavfi -i color=c=black:s=$width" 
        "x$height:r=30:d=$durationSeconds "
        "${hasMusic ? "-stream_loop -1 -i '$musicPath' " : ""}"
        "-vf \"drawtext=text='$escaped':fontcolor=yellow:"
        "fontsize=120:x=(w-text_w)/2:y=(h-text_h)/2,"
        "fade=t=in:st=0:d=2,"
        "fade=t=out:st=${durationSeconds - 3}:d=3\" "
        "${hasMusic ? "-map 0:v:0 -map 1:a:0 -shortest "
            "-af volume=${musicVolume / 100}" : "-an"} "
        "-c:v libx264 -pix_fmt yuv420p -r 30 -b:v 8M "
        "-movflags +faststart '$output'";

    final session = await FFmpegKit.execute(command);
    final code = await session.getReturnCode();

    if (code == null || !code.isValueSuccess()) {
      throw Exception(
        'Video rendering failed. Check available storage and try again.',
      );
    }

    return output;
  }
}
