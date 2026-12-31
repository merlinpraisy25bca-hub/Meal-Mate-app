import 'package:flutter/material.dart';

import '../state/restaurant_controller.dart';
import 'add_restaurant_screen.dart';

class RestaurantsScreen extends StatefulWidget {
  const RestaurantsScreen({super.key, required this.restaurantController});

  final RestaurantController restaurantController;

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  bool _wishlistOnly = false;

  void _openAddRestaurant() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddRestaurantScreen(
          restaurantController: widget.restaurantController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              FilterChip(
                label: const Text('Wishlist Only'),
                avatar: const Icon(Icons.bookmark_outline_rounded, size: 18),
                selected: _wishlistOnly,
                onSelected: (v) {
                  setState(() => _wishlistOnly = v);
                  widget.restaurantController.fetchRestaurants(
                    wishlist: v ? true : null,
                  );
                },
              ),
              const Spacer(),
              FilledButton.tonalIcon(
                onPressed: _openAddRestaurant,
                icon: const Icon(Icons.add_business_rounded, size: 18),
                label: const Text('Add Restaurant'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.restaurantController,
            builder: (context, _) {
              final ctrl = widget.restaurantController;
              if (ctrl.isLoading && ctrl.restaurants.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              if (ctrl.restaurants.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('No restaurants saved yet.'),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _openAddRestaurant,
                        icon: const Icon(Icons.add_business_rounded),
                        label: const Text('Add Your First Restaurant'),
                      ),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () => ctrl.fetchRestaurants(
                  wishlist: _wishlistOnly ? true : null,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth >= 1100
                        ? 3
                        : constraints.maxWidth >= 720
                            ? 2
                            : 1;

                    if (crossAxisCount == 1) {
                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: ctrl.restaurants.length,
                        itemBuilder: (context, index) => _RestaurantCard(
                          restaurant: ctrl.restaurants[index],
                          theme: theme,
                          onToggleWishlist: () =>
                              ctrl.toggleWishlist(ctrl.restaurants[index]),
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 108,
                      ),
                      itemCount: ctrl.restaurants.length,
                      itemBuilder: (context, index) => _RestaurantCard(
                        restaurant: ctrl.restaurants[index],
                        theme: theme,
                        onToggleWishlist: () =>
                            ctrl.toggleWishlist(ctrl.restaurants[index]),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({
    required this.restaurant,
    required this.theme,
    required this.onToggleWishlist,
  });

  final dynamic restaurant;
  final ThemeData theme;
  final VoidCallback onToggleWishlist;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Center(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primaryContainer,
                  theme.colorScheme.secondaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                restaurant.name.isNotEmpty
                    ? restaurant.name[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          title: Text(
            restaurant.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('${restaurant.cuisine} · ${restaurant.priceLabel}'),
              Text('${restaurant.visitCount} visits'),
              if (restaurant.avgRating != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 15,
                      color: Colors.amber.shade700,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      restaurant.avgRating!.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
            ],
          ),
          trailing: IconButton(
            icon: Icon(
              restaurant.isWishlist
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: restaurant.isWishlist ? theme.colorScheme.primary : null,
            ),
            tooltip: 'Toggle Wishlist',
            onPressed: onToggleWishlist,
          ),
        ),
      ),
    );
  }
}
