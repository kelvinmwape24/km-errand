class Errand {
  final int? id;
  final int studentId;
  final int? riderId;
  final String title, description, pickup, dropoff, status, createdAt, updatedAt;
  final String route; // campusToTown | insideCampus | lusakaToCampus
  final String size; // small | large | extraLarge
  final String budgetType; // typed | photo
  final String? budgetPhotoPath;
  final double? lat, lng;
  final double fee;
  Errand({this.id, required this.studentId, this.riderId, required this.title, required this.description, required this.pickup, required this.dropoff, required this.fee, required this.status, required this.createdAt, required this.updatedAt, required this.route, required this.size, required this.budgetType, this.budgetPhotoPath, this.lat, this.lng});
  Map<String, dynamic> toMap() => {'id': id, 'student_id': studentId, 'rider_id': riderId, 'title': title, 'description': description, 'pickup': pickup, 'dropoff': dropoff, 'fee': fee, 'status': status, 'created_at': createdAt, 'updated_at': updatedAt, 'route': route, 'size': size, 'budget_type': budgetType, 'budget_photo_path': budgetPhotoPath, 'lat': lat, 'lng': lng};
  factory Errand.fromMap(Map<String, dynamic> m) => Errand(
    id: m['id'] as int?, studentId: m['student_id'] as int, riderId: m['rider_id'] as int?,
    title: m['title'] as String, description: m['description'] as String,
    pickup: m['pickup'] as String, dropoff: m['dropoff'] as String,
    fee: (m['fee'] as num).toDouble(), status: m['status'] as String,
    createdAt: m['created_at'] as String, updatedAt: m['updated_at'] as String,
    route: m['route'] as String, size: m['size'] as String,
    budgetType: m['budget_type'] as String, budgetPhotoPath: m['budget_photo_path'] as String?,
    lat: (m['lat'] as num?)?.toDouble(), lng: (m['lng'] as num?)?.toDouble());
}
