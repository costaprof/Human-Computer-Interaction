import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MealApiService {
  static final String _apiKey = dotenv.env['API_KEY'] ?? '';

  static final String _baseUrl =
      'https://www.themealdb.com/api/json/v2/$_apiKey';

  final Dio _dio = Dio();

  // Search meal by name
  Future<Map<String, dynamic>?> searchMealByName(String name) async {
    final response =
        await _dio.get('$_baseUrl/search.php', queryParameters: {'s': name});
    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load meal by name');
    }
  }

  // List all meals by first letter
  Future<Map<String, dynamic>?> listMealsByFirstLetter(String letter) async {
    final response =
        await _dio.get('$_baseUrl/search.php', queryParameters: {'f': letter});
    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load meals by first letter');
    }
  }

  // Filter by ingredients
  Future<Map<String, dynamic>?> filterByIngredients(
      List<String> ingredients) async {
    final response = await _dio.get('$_baseUrl/filter.php',
        queryParameters: {'i': ingredients.join(',')});
    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load meals by ingredients');
    }
  }

  // Lookup full meal details by id
  Future<Map<String, dynamic>?> lookupMealById(String id) async {
    final response =
        await _dio.get('$_baseUrl/lookup.php', queryParameters: {'i': id});
    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load meal details by id');
    }
  }

  // Lookup a single random meal
  Future<Map<String, dynamic>?> lookupRandomMeal() async {
    final response = await _dio.get('$_baseUrl/random.php');
    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load random meal');
    }
  }

  // List all meal categories
  Future<Map<String, dynamic>?> listMealCategories() async {
    final response = await _dio.get('$_baseUrl/categories.php');
    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load meal categories');
    }
  }

  // List all Categories, Area, Ingredients
  Future<Map<String, dynamic>?> listAll(String type) async {
    final response =
        await _dio.get('$_baseUrl/list.php', queryParameters: {type: 'list'});
    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load $type list');
    }
  }

  // Filter by main ingredient
  Future<Map<String, dynamic>?> filterByMainIngredient(
      String ingredient) async {
    final response = await _dio
        .get('$_baseUrl/filter.php', queryParameters: {'i': ingredient});
    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load meals by main ingredient');
    }
  }

  // Filter by Category
  Future<Map<String, dynamic>?> filterByCategory(String category) async {
    final response = await _dio
        .get('$_baseUrl/filter.php', queryParameters: {'c': category});
    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load meals by category');
    }
  }

  // Filter by Area
  Future<Map<String, dynamic>?> filterByArea(String area) async {
    final response =
        await _dio.get('$_baseUrl/filter.php', queryParameters: {'a': area});
    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load meals by area');
    }
  }
}
