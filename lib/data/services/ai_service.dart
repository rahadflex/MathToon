import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  AiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<Map<String, dynamic>> generateMetadata({
    required String token, required String topic, required String storyJson,
  }) async {
    if (token.trim().isEmpty) throw Exception('Add your Hugging Face token in Settings first.');
    final response = await _client.post(
      Uri.parse('https://api-inference.huggingface.co/models/meta-llama/Meta-Llama-3-8B-Instruct'),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'inputs': 'Create concise YouTube metadata for this math story. Topic: $topic. Story: $storyJson'}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('AI service returned ${response.statusCode}: ${response.body}');
    }
    return {'raw': response.body, 'title': 'MathToon: $topic', 'description': 'A silent stickman math story about $topic.', 'tags': 'math,education,stickman'};
  }
}
