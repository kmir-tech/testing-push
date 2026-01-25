import 'dart:convert';

class Package {
  final int? packageid;
  final String name;
  final double price;
  final String? description;
  final String? image; // asset path or network path
  final Map<String, dynamic>?
      details; // e.g. {people: 100, eventType: [...], additional: [...]}

  // NEW: Rating info
  double? avgRating;
  int? reviewCount;
  List<Map<String, dynamic>>?
      reviews; // Each review: {username, rating, comment, date}

  Package({
    this.packageid,
    required this.name,
    required this.price,
    this.description,
    this.image,
    this.details,
    this.avgRating,
    this.reviewCount,
    this.reviews,
  });

  /// Convert Package instance to Map (for DB or API)
  Map<String, dynamic> toMap() {
    return {
      'packageid': packageid,
      'name': name,
      'price': price,
      'description': description,
      'image': image,
      'details': details != null ? jsonEncode(details) : null,
      // avgRating, reviewCount, reviews are runtime-only, not stored in DB here
    };
  }

  /// Create Package from Map (DB/API response)
  factory Package.fromMap(Map<String, dynamic> map) {
    Map<String, dynamic>? detailsMap;

    if (map['details'] != null) {
      try {
        if (map['details'] is String) {
          detailsMap = jsonDecode(map['details']) as Map<String, dynamic>;
        } else if (map['details'] is Map) {
          detailsMap = Map<String, dynamic>.from(map['details']);
        }
      } catch (_) {
        detailsMap = null;
      }
    }

    return Package(
      packageid: map['packageid'],
      name: map['name'],
      price:
          map['price'] is int ? (map['price'] as int).toDouble() : map['price'],
      description: map['description'],
      image: map['image'],
      details: detailsMap,
      // avgRating, reviewCount, reviews will be set after fetching from DB
    );
  }

  /// Convert Package to JSON string
  String toJson() => jsonEncode(toMap());

  /// Create Package from JSON string
  factory Package.fromJson(String source) =>
      Package.fromMap(jsonDecode(source));

  /// Add a new review (runtime only)
  void addReview(Map<String, dynamic> review) {
    reviews ??= [];
    reviews!.add(review);
    _recalculateRating();
  }

  /// Recalculate avgRating and reviewCount based on current reviews
  void _recalculateRating() {
    if (reviews != null && reviews!.isNotEmpty) {
      reviewCount = reviews!.length;
      avgRating =
          reviews!.map((r) => r['rating'] as double).reduce((a, b) => a + b) /
              reviewCount!;
    } else {
      reviewCount = 0;
      avgRating = 0.0;
    }
  }
}
