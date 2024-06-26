import 'package:flutter/material.dart';
import '../../widgets/item_carousel.dart';
import '../models/types.dart';
import '../global_vars.dart';
import '../search_reciep.dart';

final List<Recipe> _recipes = [
  Recipe(
      name: 'Burger',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/452791137770019/bilder/1519646/crop-642x428/all-american-burger.jpg'),
  Recipe(
      name: 'Recipe 2',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/1124231218724962/bilder/529207/crop-642x428/snickers-salat.jpg'),
  Recipe(
      name: 'Recipe 3',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/289591107806145/bilder/936384/crop-642x428/blaetterteigschnecken.jpg'),
  Recipe(
      name: 'recipe 4',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/820791186571522/bilder/1462382/crop-642x428/blaetterteig-tomaten-quadrate.jpg'),
  Recipe(
      name: 'recipe 5',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/1367341241598798/bilder/967472/crop-642x428/mini-party-quiches.jpg'),
  Recipe(
      name: 'Burger',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/452791137770019/bilder/1519646/crop-642x428/all-american-burger.jpg'),
  Recipe(
      name: 'Recipe 2',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/1124231218724962/bilder/529207/crop-642x428/snickers-salat.jpg'),
  Recipe(
      name: 'Recipe 3',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/289591107806145/bilder/936384/crop-642x428/blaetterteigschnecken.jpg'),
  Recipe(
      name: 'recipe 4',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/820791186571522/bilder/1462382/crop-642x428/blaetterteig-tomaten-quadrate.jpg'),
  Recipe(
      name: 'recipe 5',
      imageUrl:
          'https://img.chefkoch-cdn.de/rezepte/1367341241598798/bilder/967472/crop-642x428/mini-party-quiches.jpg')
];

// final Image image = Image.asset('../../assets/all-american-burger.webp');
// String imgString = Utility.base64String(
//     File('/mnt/Windoof/Users/alexa/Downloads/all-american-burger.webp').readAsBytesSync());
/*Future<Uint8List> readFile() async{
  ByteData byteData = await rootBundle.load('assets/all-american-burger.webp');
  return byteData.buffer.asUint8List();
}*/

void _onItemClicked(String itemName) {
  print('Item clicked: $itemName');
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  //ValueNotifier isSearchReciepPressed = ValueNotifier(0);
  @override
  void initState() {

    //added this : initalially search is disabled
    isSearchReciepPressed.value = false;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: isSearchReciepPressed,
        builder: (context, value, _) {
          if (isSearchReciepPressed.value) {
            return SearchReciepe(reciepeList: recipes);
          }
          return homePageRecieps();
        });
  }

  //---Recieps on Home Page
  Widget homePageRecieps() {
    return SingleChildScrollView(
      child: Column(
        children: [
          ItemCarousel<Recipe>(
            title: 'Klassiker',
            items: recipes,
            onItemClicked: _onItemClicked,
          ),
          ItemCarousel<Recipe>(
            title: 'Vegane Woche',
            items: recipes,
            onItemClicked: _onItemClicked,
          ),
          ItemCarousel<Recipe>(
            title: 'Dessert',
            items: recipes,
            onItemClicked: _onItemClicked,
          ),
        ],
      ),
    );
  }
}

