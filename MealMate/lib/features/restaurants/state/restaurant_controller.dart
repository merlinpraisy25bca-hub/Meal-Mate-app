import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../models/restaurant_model.dart';

class RestaurantController extends ChangeNotifier {
  RestaurantController(this._api);

  final ApiClient _api;

  List<RestaurantModel> restaurants = [];
  bool isLoading = false;
  String? error;

  Future<void> fetchRestaurants({String? query, bool? wishlist}) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final params = <String, String>{};
      if (query != null && query.trim().isNotEmpty) params['q'] = query.trim();
      if (wishlist != null) params['wishlist'] = wishlist.toString();

      final data = await _api.get('/restaurants', query: params) as List<dynamic>;
      restaurants = data
          .map((e) => RestaurantModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Failed to load restaurants.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<RestaurantModel?> createRestaurant({
    required String name,
    required String cuisine,
    String? address,
    int priceTier = 2,
    bool isWishlist = false,
  }) async {
    try {
      final data = await _api.post('/restaurants', body: {
        'name': name.trim(),
        'cuisine': cuisine.trim().isEmpty ? 'General' : cuisine.trim(),
        'address': address?.trim().isEmpty == true ? null : address?.trim(),
        'price_tier': priceTier,
        'is_wishlist': isWishlist,
      }) as Map<String, dynamic>;
      final created = RestaurantModel.fromJson(data);
      restaurants = [created, ...restaurants];
      notifyListeners();
      return created;
    } on ApiException catch (e) {
      error = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<void> toggleWishlist(RestaurantModel restaurant) async {
    try {
      final data = await _api.patch('/restaurants/${restaurant.id}', body: {
        'is_wishlist': !restaurant.isWishlist,
      }) as Map<String, dynamic>;
      final updated = RestaurantModel.fromJson(data);
      restaurants = [
        for (final r in restaurants) if (r.id == updated.id) updated else r,
      ];
      notifyListeners();
    } on ApiException catch (e) {
      error = e.message;
      notifyListeners();
    }
  }
}
