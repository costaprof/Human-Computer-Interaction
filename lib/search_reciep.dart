import 'package:flutter/material.dart';
import 'package:was_essen/global_decoration.dart';
import 'package:was_essen/widgets/search_box.dart';
import 'models/types.dart';
import 'widgets/filter_recipe.dart';

class SearchReciepe extends StatefulWidget {
  final List<Recipe> reciepeList;
  const SearchReciepe({super.key, required this.reciepeList});

  @override
  State<SearchReciepe> createState() => _SearchReciepeState();
}

class _SearchReciepeState extends State<SearchReciepe> {
  TextEditingController searchRecipeController = TextEditingController();

  // this is responsable to update the list dynamically depending on the length of it
  var currentListLength = ValueNotifier(0);

  //Current Reciep List that need to be filtered
  List<Recipe> currentListReciep = [];

  @override
  void initState() {
    //initialize the reciep list with the list from home page

    resetData();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
                  // onChanged: filterRecieps,
                  onSearchResults: showResult,
                  boxWidth: MediaQuery.of(context).size.width / 1.1 - 55),
              filterBtnWidget()
            ],
          ),
        ),
        const SizedBox(
          height: 10,
        ),

        //Here List of Recipe after Filtring them

        Expanded(child: recieListWidget())
      ],
    );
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
              child: Text("Empty List"),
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
  Widget reciepContainerWidget(Recipe r) {
    return Column(
      children: [
        Container(
          decoration: getBoxDeco(8, const Color.fromARGB(95, 216, 216, 216)),
          height: 100,
          width: MediaQuery.of(context).size.width / 1.1,
          child: Column(
            children: [Text(r.name)],
          ),
        ),
        //Make Extra Sppace for the Next Recipe
        const SizedBox(
          height: 10,
        )
      ],
    );
  }

  //Main Function to Filter Recieps
  //Param : String searchValue
  void filterRecieps(String searchValue) {
    //reset controller value + reset current list to old list

    if (searchValue != "") {
      List<Recipe> suggestion = currentListReciep.where((r) {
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

  void showResult(List<dynamic> results) {
    print('Search results: $results');
  }

  void resetData() {
    setState(() {
      searchRecipeController.text = "";
      currentListReciep = widget.reciepeList;
      currentListLength.value = currentListReciep.length;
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
}
