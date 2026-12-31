import 'package:flutter/material.dart';

import 'core/network/api_client.dart';
import 'features/auth/screens/auth_screen.dart';
import 'features/auth/state/auth_controller.dart';
import 'features/insights/screens/insights_screen.dart';
import 'features/meals/screens/add_meal_screen.dart';
import 'features/meals/screens/meal_feed_screen.dart';
import 'features/meals/state/meal_controller.dart';
import 'features/restaurants/screens/restaurants_screen.dart';
import 'features/restaurants/state/restaurant_controller.dart';

void main() {
  runApp(const MealMateApp());
}

class MealMateApp extends StatefulWidget {
  const MealMateApp({super.key});

  @override
  State<MealMateApp> createState() => _MealMateAppState();
}

class _MealMateAppState extends State<MealMateApp> {
  late final ApiClient _apiClient;
  late final AuthController _authController;
  late final MealController _mealController;
  late final RestaurantController _restaurantController;

  @override
  void initState() {
    super.initState();
    _apiClient = ApiClient();
    _authController = AuthController(_apiClient);
    _mealController = MealController(_apiClient);
    _restaurantController = RestaurantController(_apiClient);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meal Mate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: ListenableBuilder(
        listenable: _authController,
        builder: (context, _) {
          if (!_authController.isAuthenticated) {
            return AuthScreen(authController: _authController);
          }
          return _HomeShell(
            apiClient: _apiClient,
            authController: _authController,
            mealController: _mealController,
            restaurantController: _restaurantController,
          );
        },
      ),
    );
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell({
    required this.apiClient,
    required this.authController,
    required this.mealController,
    required this.restaurantController,
  });

  final ApiClient apiClient;
  final AuthController authController;
  final MealController mealController;
  final RestaurantController restaurantController;

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.mealController.fetchMeals();
    widget.restaurantController.fetchRestaurants();
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Meal Log', 'Restaurants', 'Insights'];
    final pages = [
      MealFeedScreen(mealController: widget.mealController),
      RestaurantsScreen(restaurantController: widget.restaurantController),
      InsightsScreen(apiClient: widget.apiClient),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_tabIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: widget.authController.logout,
          ),
        ],
      ),
      body: pages[_tabIndex],
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddMealScreen(
                      mealController: widget.mealController,
                      restaurantController: widget.restaurantController,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Log Meal'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Meals',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Restaurants',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}
