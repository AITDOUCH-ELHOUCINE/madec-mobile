class AuthUserEntity {
  const AuthUserEntity({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.matricule,
    this.phone,
    this.role = 'acheteur',
    this.paymentMode = 'especes',
    this.plafondMensuel,
    this.societe,
    this.agence,
  });

  final int id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? matricule;
  final String? phone;
  final String role;
  final String paymentMode;
  final double? plafondMensuel;
  final String? societe;
  final String? agence;

  String get fullName {
    final parts = [firstName, lastName].where((e) => e != null && e.isNotEmpty);
    return parts.isEmpty ? email : parts.join(' ');
  }
}
