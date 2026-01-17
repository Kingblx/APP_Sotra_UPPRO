class AppUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final double balance;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.balance,
  });

  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    double? balance,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      balance: balance ?? this.balance,
    );
  }
}


