// models/address.dart

class Address {
  int? id;
  final int userId;
  final String recipientName;
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String phoneNumber;
  final bool isDefault;

  Address({
    this.id,
    required this.userId,
    required this.recipientName,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.phoneNumber,
    this.isDefault = false,
  });

  // Convert a Map (from the database) into an Address object
  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      recipientName: map['recipient_name'] as String,
      street: map['street'] as String,
      city: map['city'] as String,
      state: map['state'] as String,
      postalCode: map['postal_code'] as String,
      phoneNumber: map['phone_number'] as String,
      isDefault: map['is_default'] == 1,
    );
  }

  // Convert an Address object into a Map (for insertion into the database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'recipient_name': recipientName,
      'street': street,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'phone_number': phoneNumber,
      'is_default': isDefault ? 1 : 0,
    };
  }
}