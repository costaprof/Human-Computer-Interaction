// lib/types.dart
abstract class DisplayableItem {
  String get name;
  String get imageUrl;
}

class Recipe implements DisplayableItem {
  @override
  final String name;

  @override
  final String imageUrl;

  Recipe({required this.name, required this.imageUrl});
}
