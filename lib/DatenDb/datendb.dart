import 'dart:async';

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:was_essen/DatenDb/meine_rezepte_table.dart';

import '../models/list_zutat.dart';
import '../models/rezept.dart';
import '../models/rezept_zutat.dart';
import '../models/zutat.dart';
import '../services/my_food_db.dart';
import '../models/suchbegriff.dart';
import 'rezept_zutaten_table.dart';
import 'rezepte_table.dart';
import 'stichwortsuchverlauf_table.dart';
import 'zutaten_table.dart';

// typedef RezepteListChangeCallback = void Function(List<Rezept> rezepte);

class DatenDb extends ChangeNotifier {
  // RezepteListChangeCallback? onRezepteChange;
  List<Rezept> rezepte = [];
  List<Zutat> zutaten = [];
  List<Rezept> meineRezepte = [];
  List<ListZutat> einkaufsliste = [];
  List<ListZutat> inventar = [];
  List<RezeptZutat> rezeptZutaten = [];
  List<Suchbegriff> stichwortsuchverlauf = [];
  Uint8List uNoImageAvailable = Uint8List(0);

  Rezept rezeptById = Rezept(
      id: -1,
      name: "name",
      bewertung: -1,
      zubereitung: "zubereitung",
      notizen: "notizen",
      zutaten: [],
      image: Image.asset('assets/no-image-available.jpg'));
  RezepteTable rezepteTable = RezepteTable();
  RezeptZutatenTable rezeptZutatenTable = RezeptZutatenTable();
  StichwortsuchverlaufTable stichwortsuchverlaufTable = StichwortsuchverlaufTable();
  ZutatenTable zutatenTable = ZutatenTable();
  MeineRezepteTable meineRezepteTable = MeineRezepteTable();
  MealApiService mealApiService = MealApiService();


  initialData() async {
    // print('DatenDB().initialData');
    //https://www.chefkoch.de/rezepte/452791137770019/All-American-Burger.html
    // final ByteData data1 =
    //     await rootBundle.load('assets/all-american-burger.png');
    // Uint8List bytes1 = data1.buffer.asUint8List();
    //
    // rezepteTable.addRezept(
    //     id: 1,
    //     name: 'All American Burger',
    //     zubereitung:
    //         "Die Zwiebel schälen, fein würfeln und mit dem Hackfleisch vermischen.\nDas Rinderhack mit Worcestersauce, Salz und Pfeffer kräftig würzen und daraus 4 flache Burger formen. Das Öl in einer Pfanne erhitzen und die Burger darin kräftig anbraten, anschließend auf kleiner Flamme 6 Minuten durchbraten, einmal wenden. Kurz bevor die Burger gar sind, auf jeden 1 Scheibe Käse legen und schmelzen lassen.\nIn der Zwischenzeit den Salat waschen und trocken schleudern. Die Tomaten waschen, trocknen, den grünen Stielansatz entfernen und die Tomaten in Scheiben schneiden.\nDie Hamburgerbrötchen halbieren und jeweils mit der Schnittfläche nach oben unter dem Backofengrill knusprig toasten.\nAnschließend alle unteren Hälften mit Salat belegen, darauf je 1 Burger mit geschmolzener Käsescheibe geben und mit der oberen Hälfte der Hamburgerbrötchen bedecken. Sofort servieren.\nTipp: Die All-American Burger können je nach Geschmack zusätzlich mit Gurken- und Zwiebelscheiben belegt und mit Senf oder Mayonnaise bestrichen werden. ",
    //     notizen: "",
    //     image: bytes1);
    //
    // //1 Zwiebel
    // await addZutat(name: "Zwiebel", id: 1, einheit: '');
    // await rezeptZutatenTable.addZutatZuRezept(
    //     rezeptID: 1, zutatID: 1, anzahl: 1);
    // await rezepteTable.updateRezept(
    //     id: 1,
    //     name: "Hungarian Burger",
    //     bewertung: 1.5,
    //     zubereitung: "bla",
    //     notizen: "noted");

    ByteData bNoImageAvailable =
        await rootBundle.load('assets/no-image-available.jpg');
    uNoImageAvailable = bNoImageAvailable.buffer.asUint8List();
    // await rezepteTable.updateRezeptImage(id: 1, image: bytes2);

    await addRezeptFromMfdId(id: 52932);
    await fetchRezepte();
    await fetchZutaten();
  }

  Future createTable(Database database) async {
    // print('DatenDB.createTable()');
    await database.execute("""CREATE TABLE IF NOT EXISTS Rezepte(
    "id" INTEGER, 
    "name" TEXT, 
    "bewertung" DOUBLE, 
    "zubereitung" TEXT, 
    "notizen" TEXT,
    "image" JSON , 
    PRIMARY KEY("id" AUTOINCREMENT)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Zutaten(
    "id" INTEGER, 
    "name" TEXT,
    "einheit" TEXT,
    PRIMARY KEY("id" AUTOINCREMENT)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS MeineRezepte(
    "rezeptID" INTEGER,
    PRIMARY KEY("rezeptID"),
    FOREIGN KEY (rezeptID) REFERENCES Rezepte(id)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Einkaufsliste(
    "zutatID" INTEGER,
    "anzahl" INTEGER,
    "erledigt" INTEGER,
    PRIMARY KEY("zutatID"),
    FOREIGN KEY (zutatID) REFERENCES Zutaten(id)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Inventar(
    "zutatID" INTEGER,
    "anzahl" INTEGER,
    "erledigt" INTEGER,
    PRIMARY KEY("zutatID"),
    FOREIGN KEY (zutatID) REFERENCES Zutaten(id)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Stichwortsuchverlauf(
    "id" INTEGER,
    "datetime" INTEGER,
    "suchbegriff" TEXT,
    PRIMARY KEY("id" AUTOINCREMENT)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Kochverlauf(
    "id" INTEGER,
    "datetime" INTEGER,
    "rezeptID" INTEGER,
    PRIMARY KEY("id" AUTOINCREMENT),
    FOREIGN KEY (rezeptID) REFERENCES Rezepte(id)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS RezeptZutaten(
    "rezeptID" INTEGER,
    "zutatID" INTEGER,
    "anzahl" DOUBLE,
    PRIMARY KEY(rezeptID,zutatID),
    FOREIGN KEY (rezeptID) REFERENCES Rezepte(id),
    FOREIGN KEY (zutatID) REFERENCES Zutaten(id)
    );""");
  }

  Future addToMeineRezepte(
      {required int rezeptID, double bewertung = 0}) async {
    // print('DatenDb().addToMeineRezepte(rezeptID: rezeptID)');
    await meineRezepteTable.addToMeineRezepte(rezeptID: rezeptID);
    await rezepteTable.updateRezept(id: rezeptID, bewertung: bewertung);
  }

  Future addRezept(
      {required String name,
      int id = -1,
      String zubereitung = "",
      String notizen = "",
      image}) async {
    // print('DatenDb().addRezept(name: name)');
    if (image == null || image == Image.memory(Uint8List(0))) {
      image = uNoImageAvailable;
    }
    await rezepteTable.addRezept(
        name: name,
        id: id != -1 ? id : await rezepteTable.getIdCounter(),
        zubereitung: zubereitung,
        notizen: notizen,
        image: image);
    await fetchRezepte();
  }

  Future addRezeptFromMfdId({required int id}) async {
    // print('DatenDb().addRezeptFromMfdId(id: id)');
    final response = await mealApiService.lookupMealById(id.toString());
    if (response != null && response['meals'] != null) {
      await rezepteTable.addRezeptFromMfd(response: response);
      await fetchRezepte();
    }
  }

  // debug method
  Future<void> addZutatZuRezept(
      {required int rezeptID,
        required int zutatID,
        required double anzahl
      }) async {
    //print('DatenDb().addZutatZuRezept(rezeptID: rezeptID, zutatID: zutatID, anzahl: anzahl)');
    await rezeptZutatenTable.addZutatZuRezept(rezeptID: rezeptID, zutatID: zutatID, anzahl: anzahl);
    await fetchRezeptZutaten();
  }

  Future<int> addZutat(
      {required String name, int id = -1, String einheit = ""}) async {
    // print('DatenDb().addZutat(name: name)');
    int zutatId =
        await zutatenTable.addZutat(name: name, id: id, einheit: einheit);
    if (zutatId == -1) {
      await fetchZutaten();
      notifyListeners();
      return id;
    } else {
      return zutatId;
    }
  }

  Future<void> deleteRezept({required int id}) async {
    await rezepteTable.deleteRezept(id: id);
    await fetchRezepte();
  }

  Future<void> deleteRezeptZutaten({required int rezeptID}) async {
    await rezeptZutatenTable.deleteRezeptZutaten(rezeptID: rezeptID);
    await fetchRezeptZutaten();
  }

  Future<void> fetchRezeptByID({required int id}) async {
    Rezept? lRezept = await rezepteTable.fetchRezeptByID(id: id);
    if(lRezept != null){
      rezeptById = lRezept;
      // notifyListeners();
    }
  }

  Future<void> addSuchbegriff(
      {required int id, required String suchbegriff}) async {
    int id = await stichwortsuchverlaufTable.getIdBySuchbegriff(suchbegriff: suchbegriff);
    if(id==-1){
      stichwortsuchverlaufTable.addSuchbegriff(id: id, suchbegriff: suchbegriff);
    }else{
     stichwortsuchverlaufTable.updateSuchbegriffDate(id: id);
    }
    fetchSuchverlauf();
  }

  Future<void> fetchSuchverlauf() async {
    stichwortsuchverlauf = await stichwortsuchverlaufTable.fetchSuchverlauf();
    notifyListeners();
  }

  /**
   * Aktualisiert lokale Variable List<Rezept> rezepte auf den stand der DB und
   * befüllt die Zutatenliste der jeweiligen Rezept Objekte.
   */
  Future fetchRezepte() async {
    // print('DatenDb().fetchFullRezepte()');
    rezepte = await rezepteTable.fetchRezepte();
    for (var rezept in rezepte) {
      rezept.zutaten =
          await rezeptZutatenTable.fetchZutatenByID(rezeptID: rezept.id);
    }
    notifyListeners();
  }

  //debug method
  Future fetchRezeptZutaten() async {
    // print('DatenDb().fetchRezeptZutaten()');
    rezeptZutaten = await rezeptZutatenTable.fetchRezeptZutaten();
  }

  Future<void> fetchZutaten() async {
    // print('DatenDb().fetchZutaten()');
    zutaten = await zutatenTable.fetchZutaten();
    notifyListeners();
  }

  Future<void> updateRezept({required int id,
    String name = "",
    double bewertung = -1,
    String zubereitung = "",
    String notizen = ""}) async {
    await rezepteTable.updateRezept(id: id, name: name, zubereitung: zubereitung, notizen: notizen);
    await fetchRezepte();
  }

  Future<void> updateRezeptImage(
      {required int id, required Uint8List image}) async {
    await rezepteTable.updateRezeptImage(id: id, image: image);
    await fetchRezepte();
  }
}
