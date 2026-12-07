import 'package:bagisto_app_demo/utils/app_global_data.dart';
import 'package:bagisto_app_demo/utils/app_navigation.dart';
import 'package:bagisto_app_demo/utils/route_constants.dart';
import 'package:bagisto_app_demo/utils/shared_preference_helper.dart';
import 'package:flutter/material.dart';

/// Contenedor principal con navegación inferior:
/// Inicio, Buscar, Comparar, Carrito y Cuenta.
class MainShell extends StatefulWidget {
  final Widget home;
  const MainShell({super.key, required this.home});

  static final GlobalKey<MainShellState> shellKey = GlobalKey<MainShellState>();

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _index = 0;
  int _refresh = 0;

  void goTo(int i) => setState(() {
        _index = i;
        _refresh++;
      });

  Widget _routePage(String name) {
    final route = generateRoute(RouteSettings(name: name)) as MaterialPageRoute;
    return route.builder(context);
  }

  Widget _page() {
    switch (_index) {
      case 1:
        return KeyedSubtree(key: ValueKey('s$_refresh'), child: _routePage(searchScreen));
      case 2:
        return KeyedSubtree(key: ValueKey('c$_refresh'), child: _routePage(compareScreen));
      case 3:
        return KeyedSubtree(key: ValueKey('k$_refresh'), child: _routePage(cartScreen));
      case 4:
        final logged = appStoragePref.getCustomerLoggedIn();
        return KeyedSubtree(
            key: ValueKey('a$_refresh'),
            child: _routePage(logged ? dashboardScreen : signIn));
      default:
        return widget.home;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index != 0) setState(() => _index = 0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index == 0 ? 0 : 1,
          children: [
            widget.home,
            _index == 0 ? const SizedBox.shrink() : _page(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: goTo,
          height: 64,
          destinations: [
            const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Inicio'),
            const NavigationDestination(
                icon: Icon(Icons.search), label: 'Buscar'),
            const NavigationDestination(
                icon: Icon(Icons.compare_arrows), label: 'Comparar'),
            NavigationDestination(
              icon: StreamBuilder<dynamic>(
                stream: GlobalData.cartCountController.stream,
                builder: (context, snap) {
                  final count = (snap.data as int?) ?? appStoragePref.getCartCount();
                  return Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Icon(Icons.shopping_bag_outlined),
                  );
                },
              ),
              selectedIcon: const Icon(Icons.shopping_bag),
              label: 'Carrito',
            ),
            const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Cuenta'),
          ],
        ),
      ),
    );
  }
}
