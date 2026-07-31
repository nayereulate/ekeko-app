import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'product.dart';
import 'review.dart';

enum BusinessPlan {
  free,
  plus,
  pro;

  static BusinessPlan fromName(String name) =>
      BusinessPlan.values.firstWhere((p) => p.name == name, orElse: () => BusinessPlan.free);
}

extension BusinessPlanX on BusinessPlan {
  String get label => switch (this) {
        BusinessPlan.free => 'Ekeko Free',
        BusinessPlan.plus => 'Ekeko Plus',
        BusinessPlan.pro => 'Ekeko Pro',
      };

  Color get color => switch (this) {
        BusinessPlan.free => AppColors.textMuted,
        BusinessPlan.plus => AppColors.accent,
        BusinessPlan.pro => AppColors.primary,
      };
}

class BusinessLinks {
  final String? instagram;
  final String? facebook;
  final String? tiktok;
  final String whatsappPhone; // formato internacional sin '+', ej: 59171234567
  final String? website;
  final String? mapsQuery;

  const BusinessLinks({
    this.instagram,
    this.facebook,
    this.tiktok,
    required this.whatsappPhone,
    this.website,
    this.mapsQuery,
  });

  factory BusinessLinks.fromJson(Map<String, dynamic> json) => BusinessLinks(
        instagram: json['instagram'] as String?,
        facebook: json['facebook'] as String?,
        tiktok: json['tiktok'] as String?,
        whatsappPhone: json['whatsappPhone'] as String,
        website: json['website'] as String?,
        mapsQuery: json['mapsQuery'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'instagram': instagram,
        'facebook': facebook,
        'tiktok': tiktok,
        'whatsappPhone': whatsappPhone,
        'website': website,
        'mapsQuery': mapsQuery,
      };
}

class Business {
  final String id;
  final String name;
  final String category;
  final String city;
  final String zone;
  final double lat;
  final double lng;
  final String description;
  final String avatarEmoji;
  final Color color;
  final bool isVerified;
  final double rating;
  final int reviewCount;
  final BusinessPlan plan;
  final BusinessLinks links;
  final List<Product> products;
  final List<Review> reviews;
  final int profileVisits;
  final int linkClicks;
  final int contactsGenerated;

  const Business({
    required this.id,
    required this.name,
    required this.category,
    required this.city,
    required this.zone,
    required this.lat,
    required this.lng,
    required this.description,
    required this.avatarEmoji,
    required this.color,
    required this.links,
    this.isVerified = false,
    this.rating = 0,
    this.reviewCount = 0,
    this.plan = BusinessPlan.free,
    this.products = const [],
    this.reviews = const [],
    this.profileVisits = 0,
    this.linkClicks = 0,
    this.contactsGenerated = 0,
  });

  /// Identificador legible para la URL pública del negocio, ej. "tejidos-wara".
  /// Se deriva del nombre; si dos negocios comparten nombre, se desambigua con el id.
  String get slug {
    final base = name
        .toLowerCase()
        .replaceAll(RegExp(r'[áàä]'), 'a')
        .replaceAll(RegExp(r'[éèë]'), 'e')
        .replaceAll(RegExp(r'[íìï]'), 'i')
        .replaceAll(RegExp(r'[óòö]'), 'o')
        .replaceAll(RegExp(r'[úùü]'), 'u')
        .replaceAll('ñ', 'n')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'(^-+|-+$)'), '');
    return base.isEmpty ? id : base;
  }

  Business copyWith({
    String? name,
    String? category,
    String? city,
    String? zone,
    double? lat,
    double? lng,
    String? description,
    BusinessPlan? plan,
    BusinessLinks? links,
    List<Product>? products,
  }) {
    return Business(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      city: city ?? this.city,
      zone: zone ?? this.zone,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      description: description ?? this.description,
      avatarEmoji: avatarEmoji,
      color: color,
      isVerified: isVerified,
      rating: rating,
      reviewCount: reviewCount,
      plan: plan ?? this.plan,
      links: links ?? this.links,
      products: products ?? this.products,
      reviews: reviews,
      profileVisits: profileVisits,
      linkClicks: linkClicks,
      contactsGenerated: contactsGenerated,
    );
  }

  factory Business.fromJson(Map<String, dynamic> json) => Business(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        city: json['city'] as String,
        zone: json['zone'] as String,
        lat: (json['lat'] as num?)?.toDouble() ?? 0,
        lng: (json['lng'] as num?)?.toDouble() ?? 0,
        description: json['description'] as String,
        avatarEmoji: json['avatarEmoji'] as String,
        color: Color(json['color'] as int),
        isVerified: json['isVerified'] as bool? ?? false,
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        reviewCount: json['reviewCount'] as int? ?? 0,
        plan: BusinessPlan.fromName(json['plan'] as String? ?? 'free'),
        links: BusinessLinks.fromJson(json['links'] as Map<String, dynamic>),
        products: (json['products'] as List<dynamic>?)
                ?.map((p) => Product.fromJson(p as Map<String, dynamic>))
                .toList() ??
            const [],
        reviews: (json['reviews'] as List<dynamic>?)
                ?.map((r) => Review.fromJson(r as Map<String, dynamic>))
                .toList() ??
            const [],
        profileVisits: json['profileVisits'] as int? ?? 0,
        linkClicks: json['linkClicks'] as int? ?? 0,
        contactsGenerated: json['contactsGenerated'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'city': city,
        'zone': zone,
        'lat': lat,
        'lng': lng,
        'description': description,
        'avatarEmoji': avatarEmoji,
        'color': color.toARGB32(),
        'isVerified': isVerified,
        'rating': rating,
        'reviewCount': reviewCount,
        'plan': plan.name,
        'links': links.toJson(),
        'products': products.map((p) => p.toJson()).toList(),
        'reviews': reviews.map((r) => r.toJson()).toList(),
        'profileVisits': profileVisits,
        'linkClicks': linkClicks,
        'contactsGenerated': contactsGenerated,
      };
}
