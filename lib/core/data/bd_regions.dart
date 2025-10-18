class BdRegions {
  static const String country = 'Bangladesh';

  static const List<Map<String, Object>> _data = [
    {
      'division': 'Barishal',
      'districts': [
        'Barguna',
        'Barishal',
        'Bhola',
        'Jhalokati',
        'Patuakhali',
        'Pirojpur',
      ],
    },
    {
      'division': 'Chattogram',
      'districts': [
        'Bandarban',
        'Brahmanbaria',
        'Chandpur',
        'Chattogram',
        'Cumilla',
        "Cox's Bazar",
        'Feni',
        'Khagrachhari',
        'Lakshmipur',
        'Noakhali',
        'Rangamati',
      ],
    },
    {
      'division': 'Dhaka',
      'districts': [
        'Dhaka',
        'Faridpur',
        'Gazipur',
        'Gopalganj',
        'Kishoreganj',
        'Madaripur',
        'Manikganj',
        'Munshiganj',
        'Narayanganj',
        'Narsingdi',
        'Rajbari',
        'Shariatpur',
        'Tangail',
      ],
    },
    {
      'division': 'Khulna',
      'districts': [
        'Bagerhat',
        'Chuadanga',
        'Jashore',
        'Jhenaidah',
        'Khulna',
        'Kushtia',
        'Magura',
        'Meherpur',
        'Narail',
        'Satkhira',
      ],
    },
    {
      'division': 'Mymensingh',
      'districts': ['Jamalpur', 'Mymensingh', 'Netrokona', 'Sherpur'],
    },
    {
      'division': 'Rajshahi',
      'districts': [
        'Bogura',
        'Joypurhat',
        'Naogaon',
        'Natore',
        'Nawabganj',
        'Pabna',
        'Rajshahi',
        'Sirajganj',
      ],
    },
    {
      'division': 'Rangpur',
      'districts': [
        'Dinajpur',
        'Gaibandha',
        'Kurigram',
        'Lalmonirhat',
        'Nilphamari',
        'Panchagarh',
        'Rangpur',
        'Thakurgaon',
      ],
    },
    {
      'division': 'Sylhet',
      'districts': ['Habiganj', 'Moulvibazar', 'Sunamganj', 'Sylhet'],
    },
  ];

  static List<String> get divisions =>
      _data.map((e) => e['division'] as String).toList(growable: false);

  static List<String> districtsByDivision(String? division) {
    if (division == null) return const [];
    final entry = _data.firstWhere(
      (e) => e['division'] == division,
      orElse: () => const {'division': '', 'districts': <String>[]},
    );
    return List<String>.from(entry['districts'] as List);
  }
}
