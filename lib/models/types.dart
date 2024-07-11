// lib/types.dart
abstract class DisplayableItem {
  String get name;
  String get imageUrl;
}

class Recipe extends DisplayableItem {
  @override
  final String name;
  @override
  final String imageUrl;
  final int id;

  Recipe({
    required this.name,
    required this.imageUrl,
    required this.id,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      name: json['strMeal'],
      imageUrl: json['strMealThumb'],
      id: int.parse(json['idMeal']),
    );
  }
}
