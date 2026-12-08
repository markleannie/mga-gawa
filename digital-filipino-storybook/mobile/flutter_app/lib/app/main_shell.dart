import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../features/home/providers/home_provider.dart';
import '../features/library/providers/library_provider.dart';
import '../features/profile/providers/profile_provider.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  void _selectTab(int index) {
    if (index == widget.navigationShell.currentIndex) return;
    widget.navigationShell.goBranch(index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Retained screens keep their scroll/subtab state, but their local data
      // needs refreshing after reading in a different tab.
      switch (index) {
        case 0:
          final provider = context.read<HomeProvider>();
          if (!provider.isLoading) unawaited(provider.load());
          break;
        case 2:
          final provider = context.read<LibraryProvider>();
          if (!provider.isLoading) unawaited(provider.load());
          break;
        case 3:
          final provider = context.read<ProfileProvider>();
          if (!provider.isLoading) unawaited(provider.load(evaluate: true));
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        height: (MediaQuery.textScalerOf(context).scale(14) * 1.5 + 56)
            .clamp(80.0, double.infinity),
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_books_outlined),
            selectedIcon: Icon(Icons.library_books_rounded),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outlined),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
