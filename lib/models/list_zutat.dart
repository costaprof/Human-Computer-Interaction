class ListZutat{
  final int listID;
  final int zutatID;
  final String name;
  final String einheit;
  final double menge;
  /*final*/ bool erledigt;
  
  ListZutat({
    required this.listID,
    required this.zutatID,
    required this.name,
    required this.einheit,
    required this.menge,
    required this.erledigt
});

  factory ListZutat.fromSqfliteDatabase(Map<String, dynamic> map) {
    return ListZutat(
      listID: map['id'],
      zutatID: map['zutatID'],
      name: map['name'],
      einheit: map['einheit'],
      menge: map['menge'],
      erledigt: map['erledigt']
    );
  }
}