import 'dart:io';
import 'dart:math';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:path_provider/path_provider.dart';

import 'models.dart';
import 'story_engine.dart';

class RenderException implements Exception {
  RenderException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Renders each scene as a short clip (dark background, formula text) with
/// FFmpeg, then joins the clips into one silent MP4.
///
/// It tries text overlay + H.264 first, then falls back to other encoders and
/// finally to a plain background, so a rendering problem on one device never
/// blocks producing a video.
class VideoRenderer {
  // (useText, codecIndex)
  static const List<(bool, int)> _combos = [
    (true, 0),
    (true, 1),
    (false, 0),
    (false, 1),
  ];

  static const List<List<String>> _codecs = [
    ['-c:v', 'libx264', '-preset', 'ultrafast', '-crf', '30'],
    ['-c:v', 'mpeg4', '-q:v', '6'],
  ];

  int _comboIndex = 0;
  String _lastLog = '';

  String? _findFont() {
    const candidates = [
      '/system/fonts/Roboto-Regular.ttf',
      '/system/fonts/DroidSans.ttf',
      '/system/fonts/NotoSans-Regular.ttf',
    ];
    for (final p in candidates) {
      if (File(p).existsSync()) return p;
    }
    try {
      final dir = Directory('/system/fonts');
      if (dir.existsSync()) {
        for (final e in dir.listSync()) {
          if (e is File && e.path.toLowerCase().endsWith('.ttf')) return e.path;
        }
      }
    } catch (_) {}
    return null;
  }

  static String wrapText(String text, int maxChars) {
    if (maxChars < 8) maxChars = 8;
    final words = text.split(RegExp(r'\s+'));
    final lines = <String>[];
    var current = '';
    for (final w in words) {
      if (current.isEmpty) {
        current = w;
      } else if (current.length + 1 + w.length <= maxChars) {
        current = '$current $w';
      } else {
        lines.add(current);
        current = w;
      }
    }
    if (current.isNotEmpty) lines.add(current);
    return lines.join('\n');
  }

  int _maxChars(int width, int fontSize) =>
      ((width * 0.88) / (fontSize * 0.55)).floor();

  Future<bool> _run(List<String> args) async {
    final session = await FFmpegKit.executeWithArguments(args);
    final code = await session.getReturnCode();
    if (ReturnCode.isSuccess(code)) return true;
    _lastLog = await session.getAllLogsAsString() ?? '';
    return false;
  }

  String _filter({
    required String font,
    required String titleFile,
    required String formulaFile,
    required String bodyFile,
    required int fsTitle,
    required int fsFormula,
    required int fsBody,
  }) {
    String dt(String file, int size, String y, String color) =>
        'drawtext=fontfile=$font:textfile=$file:expansion=none:'
        'fontsize=$size:fontcolor=$color:line_spacing=${(size * 0.3).round()}:'
        'x=(w-text_w)/2:y=$y';
    return [
      dt(titleFile, fsTitle, 'h*0.10', '0x8fa8ff'),
      dt(formulaFile, fsFormula, '(h-text_h)/2', 'white'),
      dt(bodyFile, fsBody, 'h*0.70', '0xcfd6e4'),
    ].join(',');
  }

  Future<bool> _encodeClip({
    required String out,
    required double seconds,
    required int w,
    required int h,
    required String? font,
    required String titleFile,
    required String formulaFile,
    required String bodyFile,
    required int fsTitle,
    required int fsFormula,
    required int fsBody,
  }) async {
    final src = 'color=c=0x101418:s=${w}x$h:r=15:d=${seconds.toStringAsFixed(2)}';
    for (var i = _comboIndex; i < _combos.length; i++) {
      final (useText, codec) = _combos[i];
      if (useText && font == null) continue;
      final args = <String>['-y', '-f', 'lavfi', '-i', src];
      if (useText) {
        args.addAll([
          '-vf',
          _filter(
            font: font!,
            titleFile: titleFile,
            formulaFile: formulaFile,
            bodyFile: bodyFile,
            fsTitle: fsTitle,
            fsFormula: fsFormula,
            fsBody: fsBody,
          ),
        ]);
      }
      args
        ..addAll(_codecs[codec])
        ..addAll(['-pix_fmt', 'yuv420p', '-r', '15', out]);
      if (await _run(args)) {
        _comboIndex = i;
        return true;
      }
    }
    return false;
  }

  Future<void> render({
    required List<Scene> scenes,
    required int durationSeconds,
    required VideoFormat format,
    required String outputPath,
    void Function(double progress)? onProgress,
  }) async {
    if (scenes.isEmpty) throw RenderException('No scenes to render.');

    final base = await getTemporaryDirectory();
    final tmp = await base.createTemp('mathtoon_');
    final font = _findFont();
    _comboIndex = 0;
    _lastLog = '';

    final w = format.width;
    final h = format.height;
    final minDim = min(w, h);
    final fsTitle = (minDim * 0.06).round();
    final fsFormula = (minDim * 0.075).round();
    final fsBody = (minDim * 0.04).round();
    final perScene = durationSeconds / scenes.length;

    try {
      final clips = <String>[];
      for (var i = 0; i < scenes.length; i++) {
        final s = scenes[i];
        final titleFile = '${tmp.path}/title_$i.txt';
        final formulaFile = '${tmp.path}/formula_$i.txt';
        final bodyFile = '${tmp.path}/body_$i.txt';
        await File(titleFile)
            .writeAsString(wrapText(s.title, _maxChars(w, fsTitle)));
        await File(formulaFile)
            .writeAsString(wrapText(s.formula, _maxChars(w, fsFormula)));
        await File(bodyFile)
            .writeAsString(wrapText(s.body, _maxChars(w, fsBody)));

        final clip = '${tmp.path}/clip_$i.mp4';
        final ok = await _encodeClip(
          out: clip,
          seconds: perScene,
          w: w,
          h: h,
          font: font,
          titleFile: titleFile,
          formulaFile: formulaFile,
          bodyFile: bodyFile,
          fsTitle: fsTitle,
          fsFormula: fsFormula,
          fsBody: fsBody,
        );
        if (!ok) {
          throw RenderException(
              'FFmpeg could not encode scene ${i + 1}.\n${_tail(_lastLog)}');
        }
        clips.add(clip);
        onProgress?.call((i + 1) / (scenes.length + 1));
      }

      final listFile = File('${tmp.path}/list.txt');
      await listFile
          .writeAsString(clips.map((p) => "file '$p'").join('\n'));

      final joined = await _run([
        '-y',
        '-f',
        'concat',
        '-safe',
        '0',
        '-i',
        listFile.path,
        '-c',
        'copy',
        outputPath,
      ]);
      if (!joined) {
        throw RenderException(
            'FFmpeg could not join the clips.\n${_tail(_lastLog)}');
      }
      onProgress?.call(1);
    } finally {
      try {
        await tmp.delete(recursive: true);
      } catch (_) {}
    }
  }

  String _tail(String log) {
    final lines = log.trim().split('\n');
    return lines.length <= 6 ? log.trim() : lines.sublist(lines.length - 6).join('\n');
  }
}
