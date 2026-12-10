class AuthUser {
  final int id;
  final String namaLengkap;
  final String email;
  final String? phone;
  final String role;

  const AuthUser({
    required this.id,
    required this.namaLengkap,
    required this.email,
    this.phone,
    required this.role,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: (json['id'] as num).toInt(),
        namaLengkap: (json['namaLengkap'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        phone: json['phone'] as String?,
        role: (json['role'] ?? '') as String,
      );

  String get initials {
    final parts = namaLengkap
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'BC';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }
}
