class ProductOptionEntity {
  final String id;
  final String name;
  final double additionalPrice;
  final bool isRequired;

  const ProductOptionEntity({
    required this.id,
    required this.name,
    required this.additionalPrice,
    required this.isRequired,
  });
}

class ProductEntity {
  final String id;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool isAvailable;
  final List<ProductOptionEntity> options;

  const ProductEntity({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    this.isAvailable = true,
    this.options = const [],
  });
}

class CategoryEntity {
  final String id;
  final String name;
  final List<ProductEntity> products;

  const CategoryEntity({
    required this.id,
    required this.name,
    this.products = const [],
  });
}

class RestaurantMenuEntity {
  final String restaurantId;
  final String restaurantName;
  final String? logoUrl;
  final String? themeColor;
  final List<CategoryEntity> categories;

  const RestaurantMenuEntity({
    required this.restaurantId,
    required this.restaurantName,
    this.logoUrl,
    this.themeColor,
    this.categories = const [],
  });
}
