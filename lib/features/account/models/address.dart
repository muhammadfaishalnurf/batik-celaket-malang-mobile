class SavedAddress {
  final int? id;
  final String label;
  final String recipientName;
  final String phone;
  final String province;
  final String city;
  final String postalCode;
  final String address;
  final bool isDefault;

  const SavedAddress({
    this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.province,
    required this.city,
    required this.postalCode,
    required this.address,
    this.isDefault = false,
  });

  factory SavedAddress.fromJson(Map<String, dynamic> json) => SavedAddress(
        id: int.tryParse(json['id']?.toString() ?? ''),
        label: json['label']?.toString() ?? '',
        recipientName: json['recipientName']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        province: json['province']?.toString() ?? '',
        city: json['city']?.toString() ?? '',
        postalCode: json['postalCode']?.toString() ?? '',
        address: json['address']?.toString() ?? '',
        isDefault: json['isDefault'] == true,
      );

  Map<String, dynamic> toJson() => {
        'label': label,
        'recipientName': recipientName,
        'phone': phone,
        'province': province,
        'city': city,
        'postalCode': postalCode,
        'address': address,
        'isDefault': isDefault,
      };

  SavedAddress copyWith({bool? isDefault}) => SavedAddress(
        id: id,
        label: label,
        recipientName: recipientName,
        phone: phone,
        province: province,
        city: city,
        postalCode: postalCode,
        address: address,
        isDefault: isDefault ?? this.isDefault,
      );

  String get fullAddress => '$address, $city, $province $postalCode';
}
