class ProductReview {
  final int? id;
  final int? orderItemId;
  final int rating;
  final String comment;
  final DateTime? createdAt;
  final String customerName;

  const ProductReview({
    this.id,
    this.orderItemId,
    required this.rating,
    required this.comment,
    this.createdAt,
    required this.customerName,
  });

  factory ProductReview.fromJson(Map<String, dynamic> json) => ProductReview(
        id: int.tryParse(json['id']?.toString() ?? ''),
        orderItemId: int.tryParse(json['orderItemId']?.toString() ?? ''),
        rating: (int.tryParse(json['rating']?.toString() ?? '') ?? 0)
            .clamp(0, 5),
        comment: json['comment']?.toString() ?? '',
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
        customerName: json['customerName']?.toString() ?? 'Pelanggan',
      );
}
