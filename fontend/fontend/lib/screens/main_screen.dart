import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';
import '../state/app_state.dart';
import 'home_screen.dart';
import 'shop_screen.dart';
import 'bag_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final _state = AppState();

  final _screens = [
    const HomeScreen(),
    const ShopScreen(),
    const BagScreen(),
    const FavoritesScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (context, _) {
        return Scaffold(
          body: IndexedStack(index: _currentIndex, children: _screens),
          bottomNavigationBar: BottomNavBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            cartCount: _state.cartCount,
          ),
        );
      },
    );
  }
}
