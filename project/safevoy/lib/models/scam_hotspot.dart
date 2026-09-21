class ScamHotspot {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String city;
  final String description;
  final String severityLevel;
  final bool verified;

  ScamHotspot({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.description,
    required this.severityLevel,
    required this.verified,
  });

  factory ScamHotspot.fromJson(Map<String, dynamic> json) {
    return ScamHotspot(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      city: json['city'] ?? '',
      description: json['description'] ?? '',
      severityLevel: json['severity_level'] ?? 'medium',
      verified: json['verified'] ?? false,
    );
  }
}