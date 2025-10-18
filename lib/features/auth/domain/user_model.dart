class AppUser {
  final String? id;
  final String name;
  final String email;
  final String phone;
  final int age;
  final String gender;
  final String division;
  final String district;
  final String exactLocation;

  AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.age,
    required this.gender,
    required this.division,
    required this.district,
    required this.exactLocation,
  });

  Map<String, dynamic> toMap({String? idOverride}) {
    return {
      'id': idOverride ?? id,
      'email': email,
      'name': name,
      'phone': phone,
      'age': age,
      'gender': gender,
      'division': division,
      'district': district,
      'exact_location': exactLocation,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id']?.toString(),
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      age: map['age'] ?? 0,
      gender: map['gender'] ?? '',
      division: map['division'] ?? '',
      district: map['district'] ?? '',
      exactLocation: map['exact_location'] ?? '',
    );
  }
}
