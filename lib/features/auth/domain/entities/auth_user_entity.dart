class AuthUserEntity {
  const AuthUserEntity({
    required this.id,
    this.email,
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
  final String? email;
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
    final parts =
        [firstName, lastName].whereType<String>().where((e) => e.isNotEmpty);
    if (parts.isNotEmpty) return parts.join(' ');
    if (matricule != null && matricule!.isNotEmpty) return matricule!;
    if (email != null && email!.isNotEmpty) return email!;
    return '';
  }
}
