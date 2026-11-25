class Lieu {
  const Lieu({
    required this.adresse,
    required this.latitude,
    required this.longitude,
  });
  final String adresse;
  final double latitude;
  final double longitude;

  factory Lieu.fromJson(Map<String, dynamic> j) => Lieu(
    adresse: j['adresse'] as String,
    latitude: (j['latitude'] as num).toDouble(),
    longitude: (j['longitude'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'adresse': adresse,
    'latitude': latitude,
    'longitude': longitude,
  };
}
