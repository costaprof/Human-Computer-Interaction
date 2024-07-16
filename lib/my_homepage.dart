import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import './pages/einkaufsliste/einkaufsliste.dart';
import 'pages/home_page.dart';
import './pages/inventar.dart';
import './pages/kochverlauf.dart';
import 'pages/meine_rezepte.dart';
import './widgets/bottom_nav_bar.dart';
import './DatenDb/datendb.dart';

var isSearchRezeptPressed = ValueNotifier(false);

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  void _onItemSelected(int index) async {
    setState(() {
      _selectedIndex = index;
      isSearchRezeptPressed.value = false;
    });

    _navigatorKey.currentState?.popUntil((route) => route.isFirst);

    // Delay the transition to match the recipe card sweep duration
    const delay = Duration(milliseconds: 300);

    switch (index) {
      case 0:
        _navigatorKey.currentState
            ?.pushReplacement(_createRoute(const HomePage(), delay: delay));
        break;
      case 1:
        _navigatorKey.currentState?.pushReplacement(
            _createRoute(const Einkaufsliste(), delay: delay));
        break;
      case 2:
        _navigatorKey.currentState
            ?.pushReplacement(_createRoute(const Inventar(), delay: delay));
        break;
      case 3:
        _navigatorKey.currentState
            ?.pushReplacement(_createRoute(const KochVerlauf(), delay: delay));
        break;
      case 4:
        _navigatorKey.currentState
            ?.pushReplacement(_createRoute(const MeineRezepte(), delay: delay));
        break;
    }
  }

  Route _createRoute(Widget page,
      {Duration delay = const Duration(milliseconds: 0)}) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = 0.0;
        const end = 1.0;
        const curve = Curves.easeInOut;

        var tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

        return FadeTransition(
          opacity: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 100),
      reverseTransitionDuration: delay,
    );
  }

  @override
  Widget build(BuildContext context) {
    var datendb = context.watch<DatenDb>();
    // datendb.initialData();

    return Scaffold(
      appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: isHomePage()
              ? titleAndSearchBtn('Was soll ich essen?')
              : _getPageTitle(_selectedIndex)),
      body: Navigator(
        key: _navigatorKey,
        onGenerateRoute: (RouteSettings settings) {
          WidgetBuilder builder;
          switch (settings.name) {
            case '/home':
              builder = (BuildContext _) => const HomePage();
              break;
            case '/einkaufsliste':
              builder = (BuildContext _) => const Einkaufsliste();
              break;
            case '/inventar':
              builder = (BuildContext _) => const Inventar();
              break;
            case '/kochverlauf':
              builder = (BuildContext _) => const KochVerlauf();
              break;
            case '/meine_rezepte':
              builder = (BuildContext _) => const MeineRezepte();
              break;
            default:
              builder = (BuildContext _) => const HomePage();
              break;
          }
          return MaterialPageRoute(builder: builder, settings: settings);
        },
      ),
      bottomNavigationBar: BottomNavBar(onItemSelected: _onItemSelected),
    );
  }

  //-- Widget that has title of Page + Search Icon
  Widget titleAndSearchBtn(String title) {
    return ValueListenableBuilder(
        valueListenable: isSearchRezeptPressed,
        builder: (context, value, _) {
          return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title),
                GestureDetector(
                    onTap: () {
                      //set search value
                      setState(() {
                        isSearchRezeptPressed.value =
                            !isSearchRezeptPressed.value;
                      });
                    },
                    child: Icon(
                        isSearchRezeptPressed.value
                            ? Icons.close
                            : Icons.search,
                        color: Colors.black))
              ]);
        });
  }

  Text _getPageTitle(int index) {
    switch (index) {
      case 0:
        return const Text('Was soll ich essen?');
      case 1:
        return const Text('Einkaufsliste');
      case 2:
        return const Text('Inventar');
      case 3:
        return const Text('Kochverlauf');
      case 4:
        return const Text('Meine Rezepte');
      default:
        return const Text('Was soll ich essen?');
    }
  }

  bool isHomePage() {
    return _selectedIndex == 0;
  }
}
