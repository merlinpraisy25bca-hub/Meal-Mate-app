import 'package:flutter/material.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/auth_screen.dart';
import 'features/auth/state/auth_controller.dart';
import 'features/insights/screens/insights_screen.dart';
import 'features/meals/screens/add_meal_screen.dart';
import 'features/meals/screens/meal_feed_screen.dart';
import 'features/meals/state/meal_controller.dart';
import 'features/restaurants/screens/add_restaurant_screen.dart';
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
      theme: AppTheme.light,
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

  Route<T> _smoothSlideRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, animation, __) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  void _openAddMeal() {
    Navigator.of(context).push(
      _smoothSlideRoute(
        AddMealScreen(
          mealController: widget.mealController,
          restaurantController: widget.restaurantController,
        ),
      ),
    );
  }

  void _openAddRestaurant() {
    Navigator.of(context).push(
      _smoothSlideRoute(
        AddRestaurantScreen(
          restaurantController: widget.restaurantController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Meal History', 'Restaurants', 'Dashboard'];
    final pages = [
      MealFeedScreen(
        key: const ValueKey('meals'),
        mealController: widget.mealController,
        restaurantController: widget.restaurantController,
      ),
      RestaurantsScreen(
        key: const ValueKey('restaurants'),
        restaurantController: widget.restaurantController,
      ),
      InsightsScreen(
        key: const ValueKey('dashboard'),
        apiClient: widget.apiClient,
        displayName: widget.authController.user?.displayName,
        onLogMeal: _openAddMeal,
        onViewMeals: () => setState(() => _tabIndex = 0),
      ),
    ];

    final activePage = AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.02, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: pages[_tabIndex],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;

        return Scaffold(
          appBar: AppBar(
            title: Text(titles[_tabIndex]),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded),
                tooltip: 'Sign Out',
                onPressed: widget.authController.logout,
              ),
            ],
          ),
          body: isWide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _tabIndex,
                      onDestinationSelected: (i) =>
                          setState(() => _tabIndex = i),
                      labelType: NavigationRailLabelType.all,
                      leading: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FloatingActionButton(
                          onPressed: _openAddMeal,
                          tooltip: 'Log Meal',
                          child: const Icon(Icons.add_rounded),
                        ),
                      ),
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.restaurant_menu_outlined),
                          selectedIcon: Icon(Icons.restaurant_menu),
                          label: Text('Meals'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.storefront_outlined),
                          selectedIcon: Icon(Icons.storefront),
                          label: Text('Restaurants'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.dashboard_outlined),
                          selectedIcon: Icon(Icons.dashboard_rounded),
                          label: Text('Dashboard'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: activePage),
                  ],
                )
              : activePage,
          floatingActionButton: !isWide && _tabIndex == 0
              ? FloatingActionButton.extended(
                  onPressed: _openAddMeal,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Log Meal'),
                )
              : !isWide && _tabIndex == 1
                  ? FloatingActionButton.extended(
                      onPressed: _openAddRestaurant,
                      icon: const Icon(Icons.add_business_rounded),
                      label: const Text('Add Restaurant'),
                    )
                  : null,
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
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
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded),
                      label: 'Dashboard',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
