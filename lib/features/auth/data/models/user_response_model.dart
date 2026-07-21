import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';

class UserResponseModel {
  const UserResponseModel({
    required this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.matricule,
    this.phone,
    this.role,
    this.paymentMode,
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
  final String? role;
  final String? paymentMode;
  final double? plafondMensuel;
  final String? societe;
  final String? agence;

  factory UserResponseModel.fromJson(Map<String, dynamic> json) {
    final root = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final plafondNode = root['plafond'];
    final plafondMap = plafondNode is Map
        ? Map<String, dynamic>.from(plafondNode)
        : const <String, dynamic>{};

    return UserResponseModel(
      id: _asInt(root['id']) ?? 0,
      email: root['email'] as String?,
      firstName: root['first_name'] as String?,
      lastName: root['last_name'] as String?,
      matricule: root['matricule'] as String?,
      phone: root['phone'] as String?,
      role: root['role'] as String?,
      paymentMode: root['payment_mode'] as String?,
      plafondMensuel: _asDouble(
        root['plafond_mensuel'] ??
            root['plafondMensuel'] ??
            plafondMap['plafond_mensuel'] ??
            plafondMap['plafondMensuel'] ??
            root['solde'] ??
            plafondMap['remaining'],
      ),
      societe: root['societe'] as String?,
      agence: root['agence'] as String?,
    );
  }

  AuthUserEntity toEntity() => AuthUserEntity(
        id: id,
        email: email,
        firstName: firstName,
        lastName: lastName,
        matricule: matricule,
        phone: phone,
        role: role ?? 'acheteur',
        paymentMode: paymentMode ?? 'especes',
        plafondMensuel: plafondMensuel,
        societe: societe,
        agence: agence,
      );

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.trim().replaceAll(',', '.'));
    }
    return null;
  }
}
