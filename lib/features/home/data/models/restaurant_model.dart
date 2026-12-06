import '../../domain/entities/restaurant_entity.dart';

class RestaurantModel extends RestaurantEntity {
  const RestaurantModel({
    required super.id,
    required super.name,
    required super.slug,
    super.logoUrl,
    super.themeColor,
    super.description,
    super.cuisineType,
    super.address,
    super.reviewsCount,
    super.averageRating,
    super.distanceInKm,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      logoUrl: json['logoUrl']?.toString(),
      themeColor: json['themeColor']?.toString(),
      description: json['description']?.toString(),
      cuisineType: json['cuisineType']?.toString(),
      address: json['address']?.toString(),
      reviewsCount: json['reviewsCount'] != null ? (json['reviewsCount'] as num).toInt() : 0,
      averageRating: json['averageRating'] != null ? (json['averageRating'] as num).toDouble() : 5.0,
      distanceInKm: json['distanceInKm'] != null ? (json['distanceInKm'] as num).toDouble() : 2.5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'logoUrl': logoUrl,
      'themeColor': themeColor,
      'description': description,
      'cuisineType': cuisineType,
      'address': address,
      'reviewsCount': reviewsCount,
      'averageRating': averageRating,
      'distanceInKm': distanceInKm,
    };
  }
}
