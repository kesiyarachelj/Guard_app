class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String role; // guard or customer
  final bool isOnline;
  final double lat;
  final double lng;

  UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.role,
    required this.isOnline,
    required this.lat,
    required this.lng,
  });

  // Convert object to Firestore Map
  Map<String, dynamic> toMap() {
    return {
      "uid": uid,
      "name": name,
      "phone": phone,
      "role": role,
      "isOnline": isOnline,
      "lat": lat,
      "lng": lng,
    };
  }

  // Convert Firestore Map to object
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map["uid"] ?? "",
      name: map["name"] ?? "",
      phone: map["phone"] ?? "",
      role: map["role"] ?? "",
      isOnline: map["isOnline"] ?? false,
      lat: (map["lat"] ?? 0).toDouble(),
      lng: (map["lng"] ?? 0).toDouble(),
    );
  }
}