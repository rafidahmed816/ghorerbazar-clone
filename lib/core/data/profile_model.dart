class ProfileModel {
  final String id; // user id
  final String? name;
  final String? email;
  final String? phone;
  final int? age;
  final String? gender;
  final String? division;
  final String? district;
  final String? exactLocation;

  const ProfileModel({
    required this.id,
    this.name,
    this.email,
    this.phone,
    this.age,
    this.gender,
    this.division,
    this.district,
    this.exactLocation,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] as String,
      name: map['name'] as String?,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      age: map['age'] == null ? null : (map['age'] as num).toInt(),
      gender: map['gender'] as String?,
      division: map['division'] as String?,
      district: map['district'] as String?,
      exactLocation: map['exact_location'] as String?,
    );
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'age': age,
      'gender': gender,
      'division': division,
      'district': district,
      'exact_location': exactLocation,
    }..removeWhere((key, value) => value == null);
  }

  ProfileModel copyWith({
    String? name,
    String? email,
    String? phone,
    int? age,
    String? gender,
    String? division,
    String? district,
    String? exactLocation,
  }) {
    return ProfileModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      division: division ?? this.division,
      district: district ?? this.district,
      exactLocation: exactLocation ?? this.exactLocation,
    );
  }
}
