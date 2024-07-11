import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'api_keys.dart';
import '../constants/api_constants.dart';

const VISION_SYSTEM_PROMPT = 'You are a food item detector. The image is from a refrigerator, pantry or other food items. Identify every food item, along with its approximate weight and amount. If you see some kind of container but don’t know what’s inside, include it, but put a “?” for the name. Only respond in json format';

class ApiService {
  final Dio _dio = Dio();

  Future<String> encodeImage(File image) async {
    final bytes = await image.readAsBytes();
    return base64Encode(bytes);
  }

  Future<String> getRecipeInspiration({required String foodItems}) async {
    try {
      final response = await _dio.post(
        "$BASE_URL/chat/completions",
        options: Options(
          headers: {
            HttpHeaders.authorizationHeader: 'Bearer $OPENAI_API_KEY',
            HttpHeaders.contentTypeHeader: "application/json",
          },
        ),
        data: jsonEncode({
          "model": 'gpt-3.5-turbo',
          "messages": [
            {
              "role": "user",
              "content":
                  "GPT, upon receiving a list of food items, construct a list of possible recipes that could be made with them. The food items are: $foodItems\nOnly respond in JSON format.",
            }
          ],
          "temperature": 0.29,
          "max_tokens": 44,
          "top_p": 1,
          "frequency_penalty": 0,
          "presence_penalty": 0,
        }),
      );

      final jsonResponse = response.data;

      if (jsonResponse['error'] != null) {
        throw HttpException(jsonResponse['error']["message"]);
      }

      return jsonResponse["choices"][0]["message"]["content"];
    } catch (error) {
      throw Exception('Error: $error');
    }
  }

  Future<String> requestIngredientListFromImage({
    required File image,
    int maxTokens = 50,
    String model = "gpt-4-vision-preview",
  }) async {
    final String base64Image = await encodeImage(image);

    try {
      final response = await _dio.post(
        "$BASE_URL/chat/completions",
        options: Options(
          headers: {
            HttpHeaders.authorizationHeader: 'Bearer $OPENAI_API_KEY',
            HttpHeaders.contentTypeHeader: "application/json",
          },
        ),
        data: jsonEncode({
          'model': model,
          'messages': [
            {
              'role': 'system',
              'content': VISION_SYSTEM_PROMPT
            },
            {
              'role': 'user',
              'content': {
                'type': 'image_url',
                'image_url': {
                  'url': 'data:image/jpeg;base64,$base64Image',
                },
              },
            },
          ],
          'max_tokens': maxTokens,
        }),
      );

      final jsonResponse = response.data;
      print(jsonResponse);
      if (jsonResponse['error'] != null) {
        throw HttpException(jsonResponse['error']["message"]);
      }
      return jsonResponse["choices"][0]["message"]["content"];
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
