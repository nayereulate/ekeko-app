class Product {
  final String id;
  final String businessId;
  final String name;
  final double price;
  final String description;
  final String emoji;
  final bool inStock;
  final bool isFeatured;
  final List<String> variants;

  const Product({
    required this.id,
    required this.businessId,
    required this.name,
    required this.price,
    required this.description,
    required this.emoji,
    this.inStock = true,
    this.isFeatured = false,
    this.variants = const [],
  });

  String get formattedPrice => 'Bs ${price.toStringAsFixed(price.truncateToDouble() == price ? 0 : 2)}';

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        businessId: json['businessId'] as String,
        name: json['name'] as String,
        price: (json['price'] as num).toDouble(),
        description: json['description'] as String,
        emoji: json['emoji'] as String,
        inStock: json['inStock'] as bool? ?? true,
        isFeatured: json['isFeatured'] as bool? ?? false,
        variants: (json['variants'] as List<dynamic>?)?.cast<String>() ?? const [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'businessId': businessId,
        'name': name,
        'price': price,
        'description': description,
        'emoji': emoji,
        'inStock': inStock,
        'isFeatured': isFeatured,
        'variants': variants,
      };
}
