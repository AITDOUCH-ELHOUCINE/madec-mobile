import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';

class UserResponseModel {
  const UserResponseModel({
    required this.id,
    required this.email,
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
  final String email;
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
    return UserResponseModel(
      id: (json['id'] as num).toInt(),
      email: json['email'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      matricule: json['matricule'] as String?,
      phone: json['phone'] as String?,
      role: json['role'] as String?,
      paymentMode: json['payment_mode'] as String?,
      plafondMensuel: (json['plafond_mensuel'] as num?)?.toDouble(),
      societe: json['societe'] as String?,
      agence: json['agence'] as String?,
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
}
