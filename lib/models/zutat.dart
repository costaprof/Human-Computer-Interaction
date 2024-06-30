class Zutat {
  String name;
  double menge;
  String einheit;
  bool available;
  bool erledigt;

  Zutat(
      {required this.name,
      this.menge = 1.0,
      this.einheit = '',
      this.available = false,
      this.erledigt = false});

  // Factory method to create a Zutat instance from a map
  factory Zutat.fromMap(Map<String, dynamic> map) {
    return Zutat(
      name: map['name'] ?? '',
      menge: map['menge']?.toDouble() ?? 1.0,
      einheit: map['einheit'] ?? '',
      available: map['available'] ?? false,
    );
  }

  // Getters
  String get getName => name;
  double get getMenge => menge;
  String get getEinheit => einheit;
  bool get getAvailable => available;

  // Setters
  set setName(String newName) {
    name = newName;
  }

  set setMenge(double newMenge) {
    menge = newMenge;
  }

  set setEinheit(String newEinheit) {
    einheit = newEinheit;
  }

  set setAvailable(bool newAvailable) {
    available = newAvailable;
  }
}
