class AddressModel {
  final String street;
  final String suite;
  final String city;
  final String zipcode;

  const AddressModel({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      street: json['street']?.toString() ?? '-',
      suite: json['suite']?.toString() ?? '-',
      city: json['city']?.toString() ?? '-',
      zipcode: json['zipcode']?.toString() ?? '-',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'suite': suite,
      'city': city,
      'zipcode': zipcode,
    };
  }

  String get fullAddress {
    final cleanStreet = _toTitleCase(street);
    final cleanSuite = _toTitleCase(suite);
    final cleanCity = _toTitleCase(city);
    return '$cleanStreet, $cleanSuite, $cleanCity ($zipcode)';
  }

  String _toTitleCase(String input) {
    return input
        .replaceAll(RegExp(r'[^a-zA-Z0-9\s-]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }
}

class DosenModel {
  static const List<String> _prefixes = ['Dr.', 'Ir.', 'M.T.', 'M.Kom.'];

  final int id;
  final String name;
  final String username;
  final String email;
  final AddressModel address;

  const DosenModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.address,
  });

  factory DosenModel.fromJson(Map<String, dynamic> json) {
    return DosenModel(
      id: json['id'] as int,
      name: json['name']?.toString() ?? '-',
      username: json['username']?.toString() ?? '-',
      email: json['email']?.toString() ?? '-',
      address: AddressModel.fromJson(
        (json['address'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'address': address.toJson(),
    };
  }

  String get displayName {
    final cleaned = name
        .replaceAll(RegExp(r'[^a-zA-Z\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleaned.isEmpty) {
      return 'Dosen ${id.toString().padLeft(2, '0')}';
    }

    final titleCased = cleaned
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');

    final prefix = _prefixes[id % _prefixes.length];
    return '$prefix $titleCased';
  }

  String get handle {
    final cleaned = username
        .replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '')
        .toLowerCase();
    if (cleaned.isEmpty) return 'dosen_$id';
    return cleaned;
  }

  String get campusEmail {
    return handle.contains('@') ? handle : '$handle@kampus.ac.id';
  }
}
