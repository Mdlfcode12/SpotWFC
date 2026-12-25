import 'package:flutter/material.dart';
import 'package:spot_wfc/features/bookmarks/presentation/screens/bookmarks_screen.dart';
import 'package:spot_wfc/features/contribute/presentation/screens/contribute_screen.dart';
import 'package:spot_wfc/features/explore/presentation/screens/explore_screen.dart';

/// Root 3-tab bottom navigation shell (PRD Section 4.1).
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  static const List<Widget> _pages = [
    ExploreScreen(),
    BookmarksScreen(),
    ContributeScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Eksplorasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded),
            label: 'Tersimpan',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Kontribusi',
          ),
        ],
      ),
    );
  }
}
