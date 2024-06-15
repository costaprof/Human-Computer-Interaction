import 'package:flutter/material.dart';
import '/einkaufsliste/einkaufsliste.dart';
import '/home_page.dart';
import '/inventory.dart';
import '/kochverlauf.dart';
import '/meine_rezepte.dart';

class AppRoutes {
  static const String home = '/';
  static const String einkaufsliste = '/einkaufsliste';
  static const String inventory = '/inventory';
  static const String kochVerlauf = '/kochVerlauf';
  static const String meineRezepte = '/meineRezepte';
  static const String scannerPage = '/scannerPage';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => HomePage());
      case einkaufsliste:
        return MaterialPageRoute(builder: (_) => Einkaufsliste());
      case inventory:
        return MaterialPageRoute(builder: (_) => Inventar());
      case kochVerlauf:
        return MaterialPageRoute(builder: (_) => KochVerlauf());
      case meineRezepte:
        return MaterialPageRoute(builder: (_) => MeineRezepte());
      default:
        return MaterialPageRoute(builder: (_) => HomePage());
    }
  }
}
