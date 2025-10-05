
class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final String bloodType;
  final String location;
  final double latitude;
  final double longitude;
  final String dateOfBirth;
  final bool isActive;
  final String createdAt;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.bloodType,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.dateOfBirth,
    required this.isActive,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'bloodType': bloodType,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'dateOfBirth': dateOfBirth,
      'isActive': isActive ? 1 : 0,
      'createdAt': createdAt,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      phone: map['phone'],
      bloodType: map['bloodType'],
      location: map['location'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      dateOfBirth: map['dateOfBirth'],
      isActive: map['isActive'] == 1,
      createdAt: map['createdAt'],
    );
  }
}
