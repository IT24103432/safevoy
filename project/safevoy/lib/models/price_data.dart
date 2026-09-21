class PriceData {
  final String id;
  final String category;
  final String itemName;
  final String city;
  final double minFairPrice;
  final double maxFairPrice;
  final String currency;

  PriceData({
    required this.id,
    required this.category,
    required this.itemName,
    required this.city,
    required this.minFairPrice,
    required this.maxFairPrice,
    required this.currency,
  });

  factory PriceData.fromJson(Map<String, dynamic> json) {
    return PriceData(
      id: json['id'].toString(),
      category: json['category'] ?? '',
      itemName: json['item_name'] ?? '',
      city: json['city'] ?? '',
      minFairPrice: (json['min_fair_price'] ?? 0).toDouble(),
      maxFairPrice: (json['max_fair_price'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'BRL',
    );
  }
}