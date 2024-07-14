import 'zutat.dart';

class ListZutat extends Zutat{

  final double menge;
  /*final*/ bool erledigt;
  
  ListZutat({
    required super.id,
    required super.name,
    required super.einheit,
    required this.menge,
    required this.erledigt
});

  factory ListZutat.fromSqfliteDatabase(Map<String, dynamic> map) {
    return ListZutat(
      id: map['zutatID'],
      name: map['name'],
      einheit: map['einheit'],
      menge: map['menge'],
      erledigt: map['erledigt']
    );
  }
}