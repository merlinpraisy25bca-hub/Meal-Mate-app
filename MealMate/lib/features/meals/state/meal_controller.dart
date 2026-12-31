import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../models/meal_model.dart';

class MealController extends ChangeNotifier {
  MealController(this._api);

  final ApiClient _api;

  List<MealLogModel> meals = [];
  bool isLoading = false;
  String? error;

  Future<void> fetchMeals({
    String? query,
    String? cuisine,
    String? mealType,
    double? minRating,
    String? tag,
    int? restaurantId,
    String? sortBy,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final params = <String, String>{};
      if (query != null && query.trim().isNotEmpty) params['q'] = query.trim();
      if (cuisine != null && cuisine.trim().isNotEmpty) {
        params['cuisine'] = cuisine.trim();
      }
      if (mealType != null && mealType.trim().isNotEmpty) {
        params['meal_type'] = mealType.trim();
      }
      if (minRating != null) params['min_rating'] = minRating.toString();
      if (tag != null && tag.trim().isNotEmpty) params['tag'] = tag.trim();
      if (restaurantId != null) {
        params['restaurant_id'] = restaurantId.toString();
      }
      if (sortBy != null && sortBy.isNotEmpty) params['sort_by'] = sortBy;

      final data = await _api.get('/meals', query: params) as List<dynamic>;
      meals = data
          .map((e) => MealLogModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Failed to load meal logs.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createMeal({
    required int restaurantId,
    required String mealType,
    required double overallRating,
    DateTime? visitedAt,
    double? totalCost,
    String? notes,
    List<DishModel> dishes = const [],
    List<String> tags = const [],
  }) async {
    try {
      final data = await _api.post('/meals', body: {
        'restaurant_id': restaurantId,
        'meal_type': mealType,
        'overall_rating': overallRating,
        if (visitedAt != null) 'visited_at': visitedAt.toUtc().toIso8601String(),
        'total_cost': totalCost,
        'notes': notes?.trim().isEmpty == true ? null : notes?.trim(),
        'dishes': dishes.map((d) => d.toJson()).toList(),
        'tags': tags,
      }) as Map<String, dynamic>;
      final created = MealLogModel.fromJson(data);
      meals = [created, ...meals];
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      error = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<MealLogModel?> updateMeal({
    required int mealId,
    required int restaurantId,
    required String mealType,
    required double overallRating,
    required DateTime visitedAt,
    double? totalCost,
    String? notes,
    List<DishModel> dishes = const [],
    List<String> tags = const [],
  }) async {
    return _updateMeal(mealId, {
      'restaurant_id': restaurantId,
      'meal_type': mealType,
      'overall_rating': overallRating,
      'visited_at': visitedAt.toUtc().toIso8601String(),
      'total_cost': totalCost,
      'notes': notes?.trim() ?? '',
      'dishes': dishes.map((d) => d.toJson()).toList(),
      'tags': tags,
    });
  }

  Future<MealLogModel?> updateMealNotes(int mealId, String notes) async {
    return _updateMeal(mealId, {'notes': notes.trim()});
  }

  Future<MealLogModel?> updateMealRating(int mealId, double rating) async {
    return _updateMeal(mealId, {'overall_rating': rating});
  }

  Future<MealLogModel?> _updateMeal(
    int mealId,
    Map<String, dynamic> body,
  ) async {
    try {
      final data = await _api.put('/meals/$mealId', body: body)
          as Map<String, dynamic>;
      final updated = MealLogModel.fromJson(data);
      meals = [
        for (final m in meals) if (m.id == updated.id) updated else m,
      ];
      notifyListeners();
      return updated;
    } on ApiException catch (e) {
      error = e.message;
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteMeal(int mealId) async {
    try {
      await _api.delete('/meals/$mealId');
      meals = meals.where((m) => m.id != mealId).toList();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      error = e.message;
      notifyListeners();
      return false;
    }
  }
}
