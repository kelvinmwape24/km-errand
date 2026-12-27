class AppUser {
  final int? id;
  final String name;
  final String phone;
  final String role;
  final String hostel;
  final String createdAt;
  AppUser({this.id, required this.name, required this.phone, required this.role, this.hostel = '', required this.createdAt});
  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'phone': phone, 'role': role, 'hostel': hostel, 'created_at': createdAt};
  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
    id: m['id'] as int?, name: m['name'] as String, phone: m['phone'] as String,
    role: m['role'] as String, hostel: (m['hostel'] as String?) ?? '', createdAt: m['created_at'] as String);
}
