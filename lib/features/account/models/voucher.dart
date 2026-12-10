class Voucher {
  final String code;
  final String name;
  final String discountType;
  final int discountValue;
  final int minimumSubtotal;
  final int? maximumDiscount;
  final DateTime? endsAt;

  const Voucher({
    required this.code,
    required this.name,
    required this.discountType,
    required this.discountValue,
    required this.minimumSubtotal,
    this.maximumDiscount,
    this.endsAt,
  });

  factory Voucher.fromJson(Map<String, dynamic> json) => Voucher(
        code: json['code']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        discountType: json['discountType']?.toString() ?? '',
        discountValue: _intValue(json['discountValue']),
        minimumSubtotal: _intValue(json['minimumSubtotal']),
        maximumDiscount: json['maximumDiscount'] == null
            ? null
            : _intValue(json['maximumDiscount']),
        endsAt: DateTime.tryParse(json['endsAt']?.toString() ?? ''),
      );
}

int _intValue(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;
