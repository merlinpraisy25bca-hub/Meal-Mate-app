class DishModel {
  const DishModel({
    this.id,
    required this.name,
    required this.rating,
    this.price,
    this.wouldOrderAgain = true,
    this.notes,
  });

  final int? id;
  final String name;
  final double rating;
  final double? price;
  final bool wouldOrderAgain;
  final String? notes;

  factory DishModel.fromJson(Map<String, dynamic> json) {
    return DishModel(
      id: json['id'] as int?,
      name: json['name'] as String,
      rating: (json['rating'] as num).toDouble(),
      price: (json['price'] as num?)?.toDouble(),
      wouldOrderAgain: json['would_order_again'] as bool? ?? true,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'rating': rating,
        'price': price,
        'would_order_again': wouldOrderAgain,
        'notes': notes,
      };
}

class PhotoModel {
  const PhotoModel({
    required this.id,
    required this.filePath,
    this.caption,
  });

  final int id;
  final String filePath;
  final String? caption;

  factory PhotoModel.fromJson(Map<String, dynamic> json) {
    return PhotoModel(
      id: json['id'] as int,
      filePath: json['file_path'] as String,
      caption: json['caption'] as String?,
    );
  }
}

class MealLogModel {
  const MealLogModel({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantCuisine,
    required this.visitedAt,
    required this.mealType,
    required this.overallRating,
    this.totalCost,
    this.notes,
    required this.createdAt,
    this.dishes = const [],
    this.photos = const [],
    this.tags = const [],
  });

  final int id;
  final int restaurantId;
  final String restaurantName;
  final String restaurantCuisine;
  final DateTime visitedAt;
  final String mealType;
  final double overallRating;
  final double? totalCost;
  final String? notes;
  final DateTime createdAt;
  final List<DishModel> dishes;
  final List<PhotoModel> photos;
  final List<String> tags;

  factory MealLogModel.fromJson(Map<String, dynamic> json) {
    final rawDishes = (json['dishes'] as List<dynamic>? ?? []);
    final rawPhotos = (json['photos'] as List<dynamic>? ?? []);
    final rawTags = (json['tags'] as List<dynamic>? ?? []);

    return MealLogModel(
      id: json['id'] as int,
      restaurantId: json['restaurant_id'] as int,
      restaurantName: json['restaurant_name'] as String? ?? '',
      restaurantCuisine: json['restaurant_cuisine'] as String? ?? '',
      visitedAt: DateTime.parse(json['visited_at'] as String),
      mealType: json['meal_type'] as String? ?? 'Dinner',
      overallRating: (json['overall_rating'] as num).toDouble(),
      totalCost: (json['total_cost'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      dishes: rawDishes
          .map((e) => DishModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      photos: rawPhotos
          .map((e) => PhotoModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      tags: rawTags
          .map((e) => (e as Map<String, dynamic>)['name'] as String)
          .toList(),
    );
  }
}
