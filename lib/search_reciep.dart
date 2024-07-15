import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'package:was_essen/global_decoration.dart';
import 'package:was_essen/models/suchbegriff.dart';
import 'package:intl/intl.dart';
import 'widgets/rezept_list.dart';

import 'DatenDb/datendb.dart';
import 'models/rezept.dart';
import 'widgets/filter_recipe.dart';

var isSearchClicked = ValueNotifier(true);

class SearchReciepe extends StatefulWidget {
  final List<Rezept> reciepeList;

  const SearchReciepe({super.key, required this.reciepeList});

  @override
  State<SearchReciepe> createState() => _SearchReciepeState();
}

class _SearchReciepeState extends State<SearchReciepe> {
  List<Rezept> _foundRezepte = [];
  List<Rezept> rezepte = [];
  String suchbegriff = "";
  TextEditingController searchRezeptController = TextEditingController();

  // this is responsable to update the list dynamically depending on the length of it
  var currentListLength = ValueNotifier(0);

  //Current Reciep List that need to be filtered
  List<Rezept> currentListReciep = [];


  List<Suchbegriff> stichwortSuchverlauf = [];

  //   SearchHistory(searchValue: "Burger", searchedAt: DateTime.now()),
  //   SearchHistory(searchValue: "lasagne", searchedAt: DateTime.now()),
  //   SearchHistory(searchValue: "tomatensuppe", searchedAt: DateTime.now()),
  //   SearchHistory(searchValue: "salat", searchedAt: DateTime.now()),
  //   SearchHistory(searchValue: "schokoladenpudding", searchedAt: DateTime.now())
  // ];

  @override
  void initState() {
    //initialize the reciep list with the list from home page
    resetData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();
    _runFilter(suchbegriff, datendb);
    // stichwortSuchverlauf = sortStichwortSuchverlauf(datendb.stichwortsuchverlauf);
    stichwortSuchverlauf = datendb.stichwortsuchverlauf;
    return Scaffold(
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                    left: 10.0, right: 10, bottom: 5, top: 5),
                child: Container(
                  height: MediaQuery
                      .of(context)
                      .size
                      .width * 0.16,
                  width: MediaQuery
                      .of(context)
                      .size
                      .width * 0.77,
                  decoration: getBoxDeco(12, Colors.grey),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: SizedBox(
                      //width: MediaQuery.of(context).size.width / 1.1 - 55,
                      child: TextField(
                        controller: searchRezeptController,
                        // autofocus: false,
                        style: const TextStyle(color: Colors.black),
                        cursorColor: Colors.black,
                        decoration: InputDecoration(
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          labelText: "Suche nach Rezept",
                          suffixIcon: getSearchIconButton(datendb: datendb),
                        ),
                        onEditingComplete: () {
                          onEditingComplete(datendb);
                        },
                      ),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  //When I click on button open a Bottom Menu
                  openFilterMenu();
                },
                child: Container(
                  height: MediaQuery
                      .of(context)
                      .size
                      .width * 0.16,
                  width: MediaQuery
                      .of(context)
                      .size
                      .width * 0.16,
                  decoration: getBoxDeco(12, Colors.grey),
                  child: const Center(
                    child: Icon(
                      Icons.tune_outlined,
                      color: Colors.black,
                    ),
                  ),
                ),
              )
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          ValueListenableBuilder(
              valueListenable: isSearchClicked,
              builder: (context, value, _) {
                if (isSearchClicked.value) {
                  return Expanded(
                    child: ListView.builder(
                        itemCount: stichwortSuchverlauf.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            //leading: stichwortSuchverlauf.elementAt(index).image,
                            title: Text(
                              stichwortSuchverlauf
                                  .elementAt(index)
                                  .suchbegriff,
                            ),
                            subtitle: Text(DateFormat('yyyy-MM-dd HH:mm:ss')
                                .format(stichwortSuchverlauf
                                .elementAt(index)
                                .datetime)),
                            onTap: () {
                              //_onItemClicked(context, _foundRezepte.elementAt(index));
                              String lSuchbegriff = stichwortSuchverlauf
                                  .elementAt(index)
                                  .suchbegriff;
                              searchRezeptController.text = suchbegriff;
                              datendb.addSuchbegriff(suchbegriff: suchbegriff);
                              setState(() {

                              });
                            },
                          );
                        }),
                  );
                } else {
                  // return Expanded(child: recieListWidget());
                  return rezeptListView(
                      rezepte: _foundRezepte, datendb: datendb);
                }
              }),
          //Here List of Recipe after Filtring them
        ],
      ),
    );
  }

  IconButton getSearchIconButton({required DatenDb datendb}) {
    if (isSearchClicked.value) {
      return IconButton(
          onPressed: () {
            onEditingComplete(datendb);
          },
          icon: const Icon(Icons.search));
    } else {
      return IconButton(
          onPressed: () {
            searchRezeptController.clear();
            setState(() {
              isSearchClicked.value = true;
            });
          },
          icon: const Icon(Icons.close));
    }
  }

  void onEditingComplete(DatenDb datendb) {
    suchbegriff = searchRezeptController.text;
    _runFilter(suchbegriff, datendb);
    datendb.addSuchbegriff(suchbegriff: suchbegriff);
    setState(() {
      isSearchClicked.value = false;
    });
  }

  void _runFilter(String enteredKeyword, DatenDb datendb) {
    List<Rezept> results = [];
    List<Rezept> dbRezept = datendb.rezepte;
    if (!listEquals(rezepte, dbRezept)) {
      rezepte = dbRezept;
    }
    if (enteredKeyword.isEmpty) {
      results = rezepte;
    } else {
      results = rezepte
          .where((rezept) =>
          rezept.name.toLowerCase().contains(enteredKeyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _foundRezepte = results;
    });
  }

  // Widget historySearchWidget() {
  //   return ValueListenableBuilder(
  //       valueListenable: isSearchClicked,
  //       builder: (context, value, _) {
  //         if (isSearchClicked.value) {
  //           return SizedBox(
  //             width: MediaQuery.of(context).size.width / 1.1,
  //             child: Column(
  //               children: [
  //                 for (int i = 0; i < stichwortSuchverlauf.length; i++)
  //                   Column(
  //                     children: [
  //                       GestureDetector(
  //                         onTap: () {
  //                           setState(() {
  //                             searchRezeptController.text = stichwortSuchverlauf
  //                                 .elementAt(i)
  //                                 .searchValue!;
  //                             filterRecieps(searchRezeptController.text);
  //                             isSearchClicked.value = false;
  //                           });
  //                         },
  //                         child: historySearchContainer(
  //                             stichwortSuchverlauf.elementAt(i).searchValue!),
  //                       ),
  //                       const SizedBox(
  //                         height: 10,
  //                       )
  //                     ],
  //                   )
  //               ],
  //             ),
  //           );
  //         }
  //
  //         return Container();
  //       });
  // }

  //value of History Search

  // Widget historySearchContainer(String searchValue) {
  //   return Container(
  //     decoration: getBoxDeco(8, Colors.white),
  //     padding: const EdgeInsets.all(8),
  //     child: Center(
  //       child: Text(searchValue),
  //     ),
  //   );
  // }

  //delete SearchHistory Btn for specific Search Value
  // Widget deleteSearchValueBtn(String searchValue) {
  //   return GestureDetector(
  //       onTap: () {
  //         setState(() {
  //           stichwortSuchverlauf
  //               .removeWhere((element) => element.searchValue == searchValue);
  //         });
  //       },
  //       child: const Icon(
  //         Icons.close,
  //         size: 20,
  //       ));
  // }

  // //--FILTER Button Widget
  // Widget filterBtnWidget() {
  //   return GestureDetector(
  //     onTap: () {
  //       //When I click on button open a Bottom Menu
  //       openFilterMenu();
  //     },
  //     child: Container(
  //       height: 50,
  //       width: 50,
  //       decoration: getBoxDeco(8, Colors.grey),
  //       child: const Center(
  //         child: Icon(
  //           Icons.tune_outlined,
  //           color: Colors.black,
  //         ),
  //       ),
  //     ),
  //   );
  // }

  //Reciep List Widget
  // Widget recieListWidget() {
  //   return ValueListenableBuilder(
  //       valueListenable: currentListLength,
  //       builder: (context, value, _) {
  //         if (currentListLength.value == 0) {
  //           return const Center(
  //               //child: Text("Leere Liste"),
  //               );
  //         }
  //         return SingleChildScrollView(
  //           child: Column(
  //             children: [
  //               for (int i = 0; i < currentListReciep.length; i++)
  //                 reciepContainerWidget(currentListReciep.elementAt(i))
  //             ],
  //           ),
  //         );
  //       });
  // }

  //-- the Main Widget to Represent the Recipe Content
  // Widget reciepContainerWidget(Rezept r) {
  //   return Column(
  //     children: [
  //       InkWell(
  //         onTap: () async {
  //           await handleRecipeClicked(context, r);
  //         },
  //         child: Container(
  //           decoration: getBoxDeco(8, const Color.fromARGB(95, 216, 216, 216)),
  //           padding: const EdgeInsets.all(2),
  //           width: MediaQuery.of(context).size.width / 1.1,
  //           child: Column(
  //             children: [
  //               Row(
  //                 children: [
  //                   imageReciepe(r),
  //                   const SizedBox(
  //                     width: 10,
  //                   ),
  //                   Flexible(
  //                     child: Text(
  //                       r.name,
  //                       softWrap: true,
  //                     ),
  //                   ),
  //                 ],
  //               )
  //             ],
  //           ),
  //         ),
  //       ),
  //       // Make Extra Sppace for the Next Recipe
  //       const SizedBox(
  //         height: 10,
  //       ),
  //     ],
  //   );
  // }

  Widget imageReciepe(Rezept r) {
    return Image(
      image: r.image.image,
      height: 200,
      width: 200,
    );
  }

  void resetData() {
    setState(() {
      // searchRezeptController.teSearchHistoryByDatext = "";
      // currentListReciep = [];
      // currentListLength.value = currentListReciep.length;
      isSearchClicked.value = true;
    });
  }

  //--open filter function
  void openFilterMenu() {
    showModalBottomSheet(
        backgroundColor: Colors.transparent,
        context: context,
        builder: (context) {
          return FilterWidget(reciepeList: _foundRezepte);
        });
  }

  //function that filters searchHistory by date
//   List<Suchbegriff> sortStichwortSuchverlauf(
//       List<Suchbegriff> pStichwortSuchverlauf) {
//     List<Suchbegriff> start = List.from(pStichwortSuchverlauf);
//     List<Suchbegriff> result = [];
//     for(int i=0;i<start.length;i++){
//       Suchbegriff? biggestDate;
//       int index=0;
//       for(int j=0;j<start.length;j++){
//         if (biggestDate == null) {
//           biggestDate = start.elementAt(j);
//         }else if(biggestDate.datetime.compareTo(start.elementAt(j).datetime)<0){
//           biggestDate = start.elementAt(j);
//           index = j;
//         }
//       }
//       result.add(biggestDate!);
//         start.removeAt(index);
//     }
//     return result;
// }

//Function that addes new Search History After the Edit Complete Event Triggered
//When you press Enter
//   void onEditSearchCompleted(String value) {
//     if (value != "") {
//       if (searchExists(value)) {
//         int foundAtIndex = stichwortSuchverlauf.indexWhere((element) =>
//             element.searchValue!.toLowerCase() == value.toLowerCase());
//         setState(() {
//           stichwortSuchverlauf.elementAt(foundAtIndex).searchedAt =
//               DateTime.now();
//         });
//       } else {
//         setState(() {
//           stichwortSuchverlauf.add(
//               SearchHistory(searchValue: value, searchedAt: DateTime.now()));
//         });
//       }
//       sortSearchHistoryByDate(stichwortSuchverlauf);
//     }
//   }
//
//   bool searchExists(String searchValue) {
//     return stichwortSuchverlauf.indexWhere((element) =>
//             element.searchValue!.toLowerCase() == searchValue.toLowerCase()) !=
//         -1;
//   }
}
