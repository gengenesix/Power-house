class Supplier {
  final String id;
  String name;
  String contactPerson;
  String email;
  String phone;
  String address;
  String category;
  bool active;

  Supplier({
    required this.id,
    required this.name,
    this.contactPerson = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.category = '',
    this.active = true,
  });

  Supplier copyWith({
    String? name,
    String? contactPerson,
    String? email,
    String? phone,
    String? address,
    String? category,
    bool? active,
  }) => Supplier(
    id: id,
    name: name ?? this.name,
    contactPerson: contactPerson ?? this.contactPerson,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    category: category ?? this.category,
    active: active ?? this.active,
  );
}
