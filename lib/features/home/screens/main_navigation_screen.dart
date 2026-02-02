import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../audios/bloc/audio_player_bloc.dart';
import '../../audios/screens/mini_player.dart';
import '../../folders/bloc/folder_bloc.dart';
import 'home_navigator.dart'; // Import HomeNavigator

import '../../profile/screens/profile_screen.dart'; // Import ProfileScreen

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final GlobalKey<NavigatorState> _homeNavigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    // We use PopScope to intercept the back button
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }

        // Include logic for Home tab (index 0)
        if (_currentIndex == 0) {
          final isFirstRouteInCurrentTab = !await _homeNavigatorKey.currentState!.maybePop();
          if (isFirstRouteInCurrentTab) {
            // If we are at the root of Home tab, let root navigator pop (exit app)
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          }
        } else {
          // If on Profile tab (or others), go back to Home first
          setState(() {
            _currentIndex = 0;
          });
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
             BlocProvider(
               create: (context) => FolderBloc(),
               child: HomeNavigator(navigatorKey: _homeNavigatorKey),
             ),
             const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                // If tapping active tab, pop to root of that tab
                if (_currentIndex == index) {
                   if (index == 0) {
                     _homeNavigatorKey.currentState?.popUntil((route) => route.isFirst);
                   }
                }
                setState(() {
                  _currentIndex = index;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
