class Reservation {
  final int id;
  final int userId;
  final int terrainId;
  final DateTime startTime;
  final DateTime endTime;
  final String status;

  Reservation({
    required this.id,
    required this.userId,
    required this.terrainId,
    required this.startTime,
    required this.endTime,
    required this.status,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'],
      userId: json['userId'],
      terrainId: json['terrainId'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      status: json['status'],
    );
  }
}
