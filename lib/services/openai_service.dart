import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

final String openAIApiKey = dotenv.env['OPENAI_API_KEY']!;
const String dalleEndpoint = 'https://api.openai.com/v1/images/generations';

class OpenAIService {
  /// prompt: teks deskripsi
  /// size: salah satu dari ['1024x1024', '1024x1792', '1792x1024']
  static Future<String?> generateImage(String prompt, String size) async {
    try {
      final response = await http.post(
        Uri.parse(dalleEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $openAIApiKey',
        },
        body: jsonEncode({
          'prompt': prompt,
          'n': 1,
          'size': size,
          'model': 'dall-e-3',
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'][0]['url'];
      } else {
        print('Error: ${response.body}');
      }
    } catch (e) {
      print('Exception: $e');
    }
    return null;
  }
}
