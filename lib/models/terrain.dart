class Terrain {
  final int id;
  final String name;
  final String address;
  final double pricePerHour;
  final int ownerId;

  Terrain({
    required this.id,
    required this.name,
    required this.address,
    required this.pricePerHour,
    required this.ownerId,
  });

  factory Terrain.fromJson(Map<String, dynamic> json) {
    return Terrain(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      pricePerHour: (json['pricePerHour'] as num).toDouble(),
      ownerId: json['ownerId'],
    );
  }
}
