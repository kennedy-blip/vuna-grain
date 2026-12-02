import 'package:flutter/material.dart';
import 'package:vuna_grain/storage/local_store.dart';
import 'package:vuna_grain/screens/drying_calc_screen.dart';
import 'package:vuna_grain/screens/grain_lots_screen.dart';
import 'package:vuna_grain/screens/dispatches_screen.dart';
import 'package:vuna_grain/screens/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});

  final LocalStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int i = 0;

  @override
  Widget build(BuildContext context) {
    final Widget page = switch (i) {
      0 => DryingCalcScreen(store: widget.store),
      1 => GrainLotsScreen(store: widget.store),
      2 => DispatchesScreen(store: widget.store),
      _ => SettingsScreen(store: widget.store),
    };
    final wide = MediaQuery.sizeOf(context).width > 850;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🌾 VunaGrain  ·  POST-HARVEST OS'),
        actions: const [
          Padding(
            padding: EdgeInsets.all(12),
            child: Chip(label: Text('Offline ready')),
          ),
        ],
      ),
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: i,
              onDestinationSelected: (value) => setState(() => i = value),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.calculate),
                  label: Text('Drying Calc'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.grain),
                  label: Text('Grain Lots'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.local_shipping),
                  label: Text('Dispatches'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings),
                  label: Text('Settings'),
                ),
              ],
            ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: KeyedSubtree(key: ValueKey(i), child: page),
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: i,
              onDestinationSelected: (value) => setState(() => i = value),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.calculate),
                  label: 'Drying Calc',
                ),
                NavigationDestination(
                  icon: Icon(Icons.grain),
                  label: 'Grain Lots',
                ),
                NavigationDestination(
                  icon: Icon(Icons.local_shipping),
                  label: 'Dispatches',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
            ),
    );
  }
}
