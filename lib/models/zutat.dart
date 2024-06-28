class Zutat {
  Zutat({
    required this.name,
    this.anzahl = 1.0,
    this.einheit = '',
    this.erledigt = false,
  });

  final String name;
  double anzahl;
  String einheit;
  bool erledigt;
}
