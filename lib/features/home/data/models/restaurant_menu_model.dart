import '../../domain/entities/restaurant_menu_entity.dart';

class ProductOptionModel extends ProductOptionEntity {
  const ProductOptionModel({
    required super.id,
    required super.name,
    required super.additionalPrice,
    required super.isRequired,
  });

  factory ProductOptionModel.fromJson(Map<String, dynamic> json) {
    return ProductOptionModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      additionalPrice: json['additionalPrice'] != null ? (json['additionalPrice'] as num).toDouble() : 0.0,
      isRequired: json['isRequired'] == true,
    );
  }
}

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    super.description,
    required super.price,
    super.imageUrl,
    super.isAvailable,
    super.options,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      price: json['price'] != null ? (json['price'] as num).toDouble() : 0.0,
      imageUrl: json['imageUrl']?.toString(),
      isAvailable: json['isAvailable'] != false,
      options: (json['options'] as List<dynamic>?)
              ?.map((o) => ProductOptionModel.fromJson(o as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    super.products,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      products: (json['products'] as List<dynamic>?)
              ?.map((p) => ProductModel.fromJson(p as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

class RestaurantMenuModel extends RestaurantMenuEntity {
  const RestaurantMenuModel({
    required super.restaurantId,
    required super.restaurantName,
    super.logoUrl,
    super.themeColor,
    super.categories,
  });

  factory RestaurantMenuModel.fromJson(Map<String, dynamic> json) {
    return RestaurantMenuModel(
      restaurantId: json['restaurantId']?.toString() ?? '',
      restaurantName: json['restaurantName']?.toString() ?? '',
      logoUrl: json['logoUrl']?.toString(),
      themeColor: json['themeColor']?.toString(),
      categories: (json['categories'] as List<dynamic>?)
              ?.map((c) => CategoryModel.fromJson(c as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
