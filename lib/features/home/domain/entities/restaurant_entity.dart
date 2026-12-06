class RestaurantEntity {
  final String id;
  final String name;
  final String slug;
  final String? logoUrl;
  final String? themeColor;
  final String? description;
  final String? cuisineType;
  final String? address;
  final int reviewsCount;
  final double averageRating;
  final double distanceInKm;

  const RestaurantEntity({
    required this.id,
    required this.name,
    required this.slug,
    this.logoUrl,
    this.themeColor,
    this.description,
    this.cuisineType,
    this.address,
    this.reviewsCount = 0,
    this.averageRating = 5.0,
    this.distanceInKm = 2.5,
  });
}
