class CuisineStatModel {
  const CuisineStatModel({
    required this.cuisine,
    required this.visits,
    required this.avgRating,
  });

  final String cuisine;
  final int visits;
  final double avgRating;

  factory CuisineStatModel.fromJson(Map<String, dynamic> json) {
    return CuisineStatModel(
      cuisine: json['cuisine'] as String,
      visits: json['visits'] as int,
      avgRating: (json['avg_rating'] as num).toDouble(),
    );
  }
}

class TopDishStatModel {
  const TopDishStatModel({
    required this.dishName,
    required this.restaurantName,
    required this.rating,
  });

  final String dishName;
  final String restaurantName;
  final double rating;

  factory TopDishStatModel.fromJson(Map<String, dynamic> json) {
    return TopDishStatModel(
      dishName: json['dish_name'] as String,
      restaurantName: json['restaurant_name'] as String,
      rating: (json['rating'] as num).toDouble(),
    );
  }
}

class StatsSummaryModel {
  const StatsSummaryModel({
    required this.totalMeals,
    required this.totalRestaurants,
    required this.totalSpend,
    this.avgRating,
    this.topCuisines = const [],
    this.topDishes = const [],
  });

  final int totalMeals;
  final int totalRestaurants;
  final double totalSpend;
  final double? avgRating;
  final List<CuisineStatModel> topCuisines;
  final List<TopDishStatModel> topDishes;

  factory StatsSummaryModel.fromJson(Map<String, dynamic> json) {
    return StatsSummaryModel(
      totalMeals: json['total_meals'] as int,
      totalRestaurants: json['total_restaurants'] as int,
      totalSpend: (json['total_spend'] as num).toDouble(),
      avgRating: (json['avg_rating'] as num?)?.toDouble(),
      topCuisines: (json['top_cuisines'] as List<dynamic>? ?? [])
          .map((e) => CuisineStatModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      topDishes: (json['top_dishes'] as List<dynamic>? ?? [])
          .map((e) => TopDishStatModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
