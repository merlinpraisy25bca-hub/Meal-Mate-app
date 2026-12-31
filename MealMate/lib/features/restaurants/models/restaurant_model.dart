class RestaurantModel {
  const RestaurantModel({
    required this.id,
    required this.name,
    required this.cuisine,
    this.address,
    required this.priceTier,
    required this.isWishlist,
    required this.createdAt,
    this.visitCount = 0,
    this.avgRating,
  });

  final int id;
  final String name;
  final String cuisine;
  final String? address;
  final int priceTier;
  final bool isWishlist;
  final DateTime createdAt;
  final int visitCount;
  final double? avgRating;

  String get priceLabel => '\$' * priceTier.clamp(1, 4);

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] as int,
      name: json['name'] as String,
      cuisine: json['cuisine'] as String? ?? 'General',
      address: json['address'] as String?,
      priceTier: json['price_tier'] as int? ?? 2,
      isWishlist: json['is_wishlist'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      visitCount: json['visit_count'] as int? ?? 0,
      avgRating: (json['avg_rating'] as num?)?.toDouble(),
    );
  }
}
