import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class YouTubeService {
  YouTubeService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const _base = 'https://www.googleapis.com/upload/youtube/v3/videos';

  Future<String> uploadVideo({
    required String accessToken, required String filePath,
    required String title, required String description, required List<String> tags,
    String privacy = 'public',
  }) async {
    final file = File(filePath);
    if (!await file.exists()) throw Exception('The rendered video file could not be found.');
    final length = await file.length();
    final init = await _client.post(Uri.parse('$_base?uploadType=resumable&part=snippet,status'),
      headers: {'Authorization':'Bearer $accessToken','Content-Type':'application/json; charset=UTF-8',
        'X-Upload-Content-Length':'$length','X-Upload-Content-Type':'video/mp4'},
      body: jsonEncode({'snippet': {'title': title, 'description': description, 'tags': tags, 'categoryId':'27'},
        'status': {'privacyStatus': privacy, 'selfDeclaredMadeForKids': false}}));
    if (init.statusCode != 200) throw Exception('YouTube upload could not start (${init.statusCode}). ${init.body}');
    final uploadUrl = init.headers['location'];
    if (uploadUrl == null) throw Exception('YouTube did not return an upload address.');
    final response = await _client.put(Uri.parse(uploadUrl),
      headers: {'Authorization':'Bearer $accessToken','Content-Type':'video/mp4','Content-Length':'$length'},
      body: file.openRead().cast<List<int>>().fold<List<int>>([], (a, b) => a..addAll(b)));
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('YouTube upload failed (${response.statusCode}). ${response.body}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['id'] as String? ?? '';
  }
}
