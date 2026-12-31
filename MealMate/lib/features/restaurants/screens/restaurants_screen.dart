import 'package:flutter/material.dart';

import '../state/restaurant_controller.dart';

class RestaurantsScreen extends StatelessWidget {
  const RestaurantsScreen({super.key, required this.restaurantController});

  final RestaurantController restaurantController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: restaurantController,
      builder: (context, _) {
        if (restaurantController.isLoading &&
            restaurantController.restaurants.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (restaurantController.restaurants.isEmpty) {
          return const Center(
            child: Text('No restaurants saved yet.'),
          );
        }
        return RefreshIndicator(
          onRefresh: () => restaurantController.fetchRestaurants(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: restaurantController.restaurants.length,
            itemBuilder: (context, index) {
              final r = restaurantController.restaurants[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(r.name.isNotEmpty ? r.name[0].toUpperCase() : '?'),
                  ),
                  title: Text(r.name),
                  subtitle: Text(
                    '${r.cuisine} · ${r.priceLabel} · ${r.visitCount} visits'
                    '${r.avgRating != null ? ' · ${r.avgRating!.toStringAsFixed(1)} ★' : ''}',
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      r.isWishlist ? Icons.bookmark : Icons.bookmark_border,
                    ),
                    tooltip: 'Toggle Wishlist',
                    onPressed: () => restaurantController.toggleWishlist(r),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
