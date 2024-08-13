import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:was_essen/utils.dart';
import 'models/rezept.dart';
import 'DatenDb/datendb.dart';
import 'package:was_essen/global_decoration.dart';
import 'package:was_essen/models/search_History.dart';
import 'package:was_essen/search_box.dart';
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
  TextEditingController searchRecipeController = TextEditingController();

  // this is responsable to update the list dynamically depending on the length of it
  var currentListLength = ValueNotifier(0);

  //Current Reciep List that need to be filtered
  List<Rezept> currentListReciep = [];

  //@ 07/07/2024
  //Made a List<SearchHistory> Class (Check Models) That Has by Default 5 SearchHistories with the Same SearchDate (DateTime.now())

  List<SearchHistory> historySearchList = [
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
    sortSearchHistoryByDate(historySearchList);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();

    return Column(
      children: [
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          width: MediaQuery.of(context).size.width / 1.1,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SearchBox(
                hintText: "",
                controller: searchRecipeController,
                onChanged: filterRecieps,
                boxWidth: MediaQuery.of(context).size.width / 1.1 - 55,
                onEditFinished: onEditSearchCompleted,
              ),
              filterBtnWidget()
            ],
          ),
        ),
        const SizedBox(
          height: 10,
        ),

        //Show Last Search History filtered on DateTime

        historySearchWidget(),
        const SizedBox(
          height: 10,
        ),
        //Here List of Recipe after Filtring them

        Expanded(child: recieListWidget())
      ],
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
                  for (int i = 0; i < historySearchList.length; i++)
                    Column(
                      children: [
                        
                        GestureDetector(
                        onTap: () {
                          setState(() {
                            searchRecipeController.text =
                                historySearchList.elementAt(i).searchValue!;
                            filterRecieps(searchRecipeController.text);
                            isSearchClicked.value = false;
                          });
                        },
                        child: historySearchContainer(
                            historySearchList.elementAt(i).searchValue!),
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
            historySearchList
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
        decoration: getBoxDeco(8, Colors.purple.shade100),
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
      searchRecipeController.text = "";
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
        int foundAtIndex = historySearchList.indexWhere((element) =>
            element.searchValue!.toLowerCase() == value.toLowerCase());
        setState(() {
          historySearchList.elementAt(foundAtIndex).searchedAt = DateTime.now();
        });
      } else {
        setState(() {
          historySearchList.add(
              SearchHistory(searchValue: value, searchedAt: DateTime.now()));
        });
      }
      sortSearchHistoryByDate(historySearchList);
    }
  }

  bool searchExists(String searchValue) {
    return historySearchList.indexWhere((element) =>
            element.searchValue!.toLowerCase() == searchValue.toLowerCase()) !=
        -1;
  }
}
