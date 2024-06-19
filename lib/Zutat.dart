class Zutat {
  String name;
  double menge;
  String einheit;
  bool available;

  Zutat(this.name, this.menge, this.einheit, this.available);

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