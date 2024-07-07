import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:was_essen/models/rezept.dart';

import 'rezept_zutaten_table.dart';
import 'rezepte_table.dart';
import 'zutaten_table.dart';

class DatenDb extends ChangeNotifier {
  List<Rezept> rezepte = [];
  Rezept rezeptById = Rezept(
      id: -1,
      name: "name",
      bewertung: -1,
      zubereitung: "zubereitung",
      notizen: "notizen",
      image: Image.memory(Uint8List(0)));
  RezepteTable rezepteTable = RezepteTable();
  RezeptZutatenTable rezeptZutatenTable = RezeptZutatenTable();
  ZutatenTable zutatenTable = ZutatenTable();

  get database => null;

  initialData() async {
    //https://www.chefkoch.de/rezepte/452791137770019/All-American-Burger.html
    final ByteData data1 =
        await rootBundle.load('assets/all-american-burger.png');
    Uint8List bytes = data1.buffer.asUint8List();

    rezepteTable.addRezept(
        id: 1,
        name: 'All American Burger',
        zubereitung:
            "Die Zwiebel schälen, fein würfeln und mit dem Hackfleisch vermischen.\nDas Rinderhack mit Worcestersauce, Salz und Pfeffer kräftig würzen und daraus 4 flache Burger formen. Das Öl in einer Pfanne erhitzen und die Burger darin kräftig anbraten, anschließend auf kleiner Flamme 6 Minuten durchbraten, einmal wenden. Kurz bevor die Burger gar sind, auf jeden 1 Scheibe Käse legen und schmelzen lassen.\nIn der Zwischenzeit den Salat waschen und trocken schleudern. Die Tomaten waschen, trocknen, den grünen Stielansatz entfernen und die Tomaten in Scheiben schneiden.\nDie Hamburgerbrötchen halbieren und jeweils mit der Schnittfläche nach oben unter dem Backofengrill knusprig toasten.\nAnschließend alle unteren Hälften mit Salat belegen, darauf je 1 Burger mit geschmolzener Käsescheibe geben und mit der oberen Hälfte der Hamburgerbrötchen bedecken. Sofort servieren.\nTipp: Die All-American Burger können je nach Geschmack zusätzlich mit Gurken- und Zwiebelscheiben belegt und mit Senf oder Mayonnaise bestrichen werden. ",
        notizen: "",
        image: bytes);


    //1 Zwiebel
    await zutatenTable.addZutat(name: "Zwiebel", id: 1);
    await rezeptZutatenTable.addZutatZuRezept(
        rezeptID: 1, zutatID: 1, anzahl: 1, einheit: '');
    await fetchRezepte();
  }

  Future<void> createTable(Database database) async {
    await database.execute("""CREATE TABLE IF NOT EXISTS Rezepte(
    "id" INTEGER, 
    "name" TEXT DEFAULT "", 
    "bewertung" INTEGER DEFAULT 0, 
    "zubereitung" TEXT DEFAULT "", 
    "notizen" TEXT DEFAULT "",
    "image" JSON , 
    PRIMARY KEY("id" AUTOINCREMENT)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Zutaten(
    "id" INTEGER, 
    "name" TEXT,
    PRIMARY KEY("id" AUTOINCREMENT)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS MeineRezepte(
    "rezeptID" INTEGER,
    PRIMARY KEY("rezeptID"),
    FOREIGN KEY (rezeptID) REFERENCES Rezepte(id)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Einkaufsliste(
    "zutatID" INTEGER,
    "eingekauft" INTEGER,
    PRIMARY KEY("zutatID"),
    FOREIGN KEY (zutatID) REFERENCES Zutaten(id)
    );""");

    await database.execute("""CREATE TABLE IF NOT EXISTS Inventar(
    "zutatID" INTEGER,
    "eingekauft" INTEGER,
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
    "einheit" TEXT,
    PRIMARY KEY(rezeptID,zutatID),
    FOREIGN KEY (rezeptID) REFERENCES Rezepte(id),
    FOREIGN KEY (zutatID) REFERENCES Zutaten(id)
    );""");
  }

  Future addRezept(
      {required String name,
      int id = -1,
      String zubereitung = "",
      String notizen = "",
      image}) async {
    await rezepteTable.addRezept(
        name: name,
        id: id,
        zubereitung: zubereitung,
        notizen: notizen,
        image: image);
    await fetchRezepte();
  }

  Future fetchRezepte() async {
    rezepte = await rezepteTable.fetchRezepte();
    for (var rezept in rezepte) {
      rezept.zutaten =
          await rezeptZutatenTable.fetchZutatenByID(rezeptID: rezept.id);
    }
  }

  Future<void> deleteRecipeById(int id) async {
    final db = await database;
    try {
      await db.delete(
        'Rezepte',
        where: 'id = ?',
        whereArgs: [id],
      );
      await fetchRezepte(); // Refresh the list of recipes after deletion
      notifyListeners(); // Notify UI components of the change.
    } catch (e) {
      print('Error deleting recipe: $e');
    }
  }
}


