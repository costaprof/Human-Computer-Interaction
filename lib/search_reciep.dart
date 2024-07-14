import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:was_essen/global_decoration.dart';
import 'package:was_essen/models/search_History.dart';
import 'package:was_essen/utils.dart';

import 'DatenDb/datendb.dart';
import 'models/rezept.dart';
//import 'models/types.dart';
import 'widgets/filter_recipe.dart';

var isSearchClicked = ValueNotifier(true);

class SearchReciepe extends StatefulWidget {
  final List<Rezept> reciepeList;

  const SearchReciepe({super.key, required this.reciepeList});

  @override
  State<SearchReciepe> createState() => _SearchReciepeState();
}

class _SearchReciepeState extends State<SearchReciepe> {
  TextEditingController searchRezeptController = TextEditingController();

  // this is responsable to update the list dynamically depending on the length of it
  var currentListLength = ValueNotifier(0);

  //Current Reciep List that need to be filtered
  List<Rezept> currentListReciep = [];

  //@ 07/07/2024
  //Made a List<SearchHistory> Class (Check Models) That Has by Default 5 SearchHistories with the Same SearchDate (DateTime.now())

  List<SearchHistory> stichwortSuchverlauf = [
    SearchHistory(searchValue: "Burger", searchedAt: DateTime.now()),
    SearchHistory(searchValue: "lasagne", searchedAt: DateTime.now()),
    SearchHistory(searchValue: "tomatensuppe", searchedAt: DateTime.now()),
    SearchHistory(searchValue: "salat", searchedAt: DateTime.now()),
    SearchHistory(searchValue: "schokoladenpudding", searchedAt: DateTime.now())
  ];

  @override
  void initState() {
    //initialize the reciep list with the list from home page
    resetData();
    sortSearchHistoryByDate(stichwortSuchverlauf);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();
    return Scaffold(
      body: Column(
        children: [
          // const SizedBox(
          //   height: 10,
          // ),
          Container(
            // width: MediaQuery.of(context).size.width / 1.1 - 55,
            decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey),
            child: /*SizedBox(
              width: MediaQuery.of(context).size.width / 1.1,
              child:*/ Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width / 1.1 - 55,
                    child: TextField(
                      controller: searchRezeptController,
                      autofocus: false,
                      style: const TextStyle(color: Colors.black),
                      cursorColor: Colors.black,
                      decoration: const InputDecoration(
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        border: OutlineInputBorder(),
                        fillColor: Colors.grey,
                        hintText: "Suche Rezept",
                        hintStyle: TextStyle(color: Colors.black),
                        // suffix: IconButton(onPressed: () => widget.controller.clear, icon: icon)
                      ),
                      onEditingComplete: () {
                        onEditSearchCompleted(searchRezeptController.text);
                        filterRecieps(searchRezeptController.text);
                        isSearchClicked.value = false;
                      },
                      onTap: () {
                        setState(() {
                          isSearchClicked.value = true;
                        });
                      },
                      /*onChanged: (val) {
                    widget.onChanged(val);
                                },*/
                    ),
                  ),
                  // SearchBox(
                  //   hintText: "",
                  //   controller: searchRecipeController,
                  //   onChanged: filterRecieps,
                  //   boxWidth: MediaQuery.of(context).size.width / 1.1 - 55,
                  //   onEditFinished: onEditSearchCompleted,
                  // ),
                  GestureDetector(
                    onTap: () {
                      //When I click on button open a Bottom Menu
                      openFilterMenu();
                    },
                    child: Container(
                      height: 50,
                      width: 50,
                      decoration: getBoxDeco(8, Colors.grey),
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
            // ),
          ),
          // const SizedBox(
          //   height: 10,
          // ),
      
          //Show Last Search History filtered on DateTime
      
          historySearchWidget(),
          const SizedBox(
            height: 10,
          ),
          //Here List of Recipe after Filtring them
      
          Expanded(child: recieListWidget())
        ],
      ),
    );
  }

  Widget historySearchWidget() {
    return ValueListenableBuilder(
        valueListenable: isSearchClicked,
        builder: (context, value, _) {
          if (isSearchClicked.value) {
            return SizedBox(
              width: MediaQuery.of(context).size.width / 1.1,
              child: Column(
                children: [
                  for (int i = 0; i < stichwortSuchverlauf.length; i++)
                    Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              searchRezeptController.text = stichwortSuchverlauf
                                  .elementAt(i)
                                  .searchValue!;
                              filterRecieps(searchRezeptController.text);
                              isSearchClicked.value = false;
                            });
                          },
                          child: historySearchContainer(
                              stichwortSuchverlauf.elementAt(i).searchValue!),
                        ),
                        const SizedBox(
                          height: 10,
                        )
                      ],
                    )
                ],
              ),
            );
          }

          return Container();
        });
  }

  //value of History Search

  Widget historySearchContainer(String searchValue) {
    return Container(
      decoration: getBoxDeco(8, Colors.white),
      padding: const EdgeInsets.all(8),
      child: Center(
        child: Text(searchValue),
      ),
    );
  }

  //delete SearchHistory Btn for specific Search Value
  Widget deleteSearchValueBtn(String searchValue) {
    return GestureDetector(
        onTap: () {
          setState(() {
            stichwortSuchverlauf
                .removeWhere((element) => element.searchValue == searchValue);
          });
        },
        child: const Icon(
          Icons.close,
          size: 20,
        ));
  }

  //--FILTER Button Widget
  Widget filterBtnWidget() {
    return GestureDetector(
      onTap: () {
        //When I click on button open a Bottom Menu
        openFilterMenu();
      },
      child: Container(
        height: 50,
        width: 50,
        decoration: getBoxDeco(8, Colors.grey),
        child: const Center(
          child: Icon(
            Icons.tune_outlined,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  //Reciep List Widget
  Widget recieListWidget() {
    return ValueListenableBuilder(
        valueListenable: currentListLength,
        builder: (context, value, _) {
          if (currentListLength.value == 0) {
            return const Center(
                //child: Text("Leere Liste"),
                );
          }
          return SingleChildScrollView(
            child: Column(
              children: [
                for (int i = 0; i < currentListReciep.length; i++)
                  reciepContainerWidget(currentListReciep.elementAt(i))
              ],
            ),
          );
        });
  }

  //-- the Main Widget to Represent the Recipe Content
  Widget reciepContainerWidget(Rezept r) {
    return Column(
      children: [
        InkWell(
          onTap: () async {
            await handleRecipeClicked(context, r);
          },
          child: Container(
            decoration: getBoxDeco(8, const Color.fromARGB(95, 216, 216, 216)),
            padding: const EdgeInsets.all(2),
            width: MediaQuery.of(context).size.width / 1.1,
            child: Column(
              children: [
                Row(
                  children: [
                    imageReciepe(r),
                    const SizedBox(
                      width: 10,
                    ),
                    Flexible(
                      child: Text(
                        r.name,
                        softWrap: true,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
        // Make Extra Sppace for the Next Recipe
        const SizedBox(
          height: 10,
        ),
      ],
    );
  }

  Widget imageReciepe(Rezept r) {
    return Image(
      image: r.image.image,
      height: 200,
      width: 200,
    );
  }

  //Main Function to Filter Recieps
  //Param : String searchValue
  void filterRecieps(String searchValue) {
    //reset controller value + reset current list to old list
    currentListReciep = widget.reciepeList;
    if (searchValue != "") {
      List<Rezept> suggestion = currentListReciep.where((r) {
        String reciepeName = r.name.toLowerCase();

        return reciepeName.contains(searchValue);
      }).toList();

      setState(() {
        currentListReciep = suggestion;
        currentListLength.value = currentListReciep.length;
      });
    } else {
      resetData();
    }
  }

  void resetData() {
    setState(() {
      searchRezeptController.text = "";
      currentListReciep = [];
      currentListLength.value = currentListReciep.length;
      isSearchClicked.value = true;
    });
  }

  //--open filter function
  void openFilterMenu() {
    showModalBottomSheet(
        backgroundColor: Colors.transparent,
        context: context,
        builder: (context) {
          return FilterWidget(reciepeList: currentListReciep);
        });
  }

  //function that filters searchHistory by date
  void sortSearchHistoryByDate(List<SearchHistory> historySearchList) {
    setState(() {
      historySearchList.sort((a, b) => b.searchedAt!.compareTo(a.searchedAt!));
    });
  }

  //Function that addes new Search History After the Edit Complete Event Triggered
  //When you press Enter
  void onEditSearchCompleted(String value) {
    if (value != "") {
      if (searchExists(value)) {
        int foundAtIndex = stichwortSuchverlauf.indexWhere((element) =>
            element.searchValue!.toLowerCase() == value.toLowerCase());
        setState(() {
          stichwortSuchverlauf.elementAt(foundAtIndex).searchedAt =
              DateTime.now();
        });
      } else {
        setState(() {
          stichwortSuchverlauf.add(
              SearchHistory(searchValue: value, searchedAt: DateTime.now()));
        });
      }
      sortSearchHistoryByDate(stichwortSuchverlauf);
    }
  }

  bool searchExists(String searchValue) {
    return stichwortSuchverlauf.indexWhere((element) =>
            element.searchValue!.toLowerCase() == searchValue.toLowerCase()) !=
        -1;
  }
}
