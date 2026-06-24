import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class HuggingFaceService {
  static const String _apiToken =
      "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";
  static const String _url =
      "https://router.huggingface.co/hf-inference/models/black-forest-labs/FLUX.1-schnell";

  static Future<Uint8List> generateImage(String prompt) async {
    final response = await http.post(
      Uri.parse(_url),
      headers: {
        "Authorization": "Bearer $_apiToken",
        "Content-Type": "application/json",
      },
      body: jsonEncode({"inputs": prompt}),
    );

    if (response.statusCode != 200) {
      throw Exception(
          "Error al generar imagen (${response.statusCode}): ${response.body}");
    }

    return response.bodyBytes;
  }
}
