class Vendor {
  final String id;
  final String name;
  final String city;
  final String category;
  final double latitude;
  final double longitude;
  final double averageRating;
  final int totalReviews;
  final bool isTrusted;

  Vendor({
    required this.id,
    required this.name,
    required this.city,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.averageRating,
    required this.totalReviews,
    required this.isTrusted,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      city: json['city'] ?? '',
      category: json['category'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      averageRating: (json['average_rating'] ?? 0).toDouble(),
      totalReviews: (json['total_reviews'] ?? 0) as int,
      isTrusted: json['is_trusted'] ?? false,
    );
  }
}