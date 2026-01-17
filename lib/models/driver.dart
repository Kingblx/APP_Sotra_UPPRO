class Driver {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String licenseNumber;
  final String? busLineId; // Ligne de bus assignée
  final bool isActive;

  const Driver({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.licenseNumber,
    this.busLineId,
    this.isActive = true,
  });
}
