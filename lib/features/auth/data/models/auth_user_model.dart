class AuthUserModel {
  const AuthUserModel({
    required this.id,
    required this.matricule,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  final int id;
  final String matricule;
  final String firstName;
  final String lastName;
  final String email;

  factory AuthUserModel.fromJson(Map<String, dynamic> json) => AuthUserModel(
        id: (json['id'] as num?)?.toInt() ?? 0,
        matricule: json['matricule'] as String? ?? '',
        firstName: json['first_name'] as String? ?? json['firstName'] as String? ?? '',
        lastName: json['last_name'] as String? ?? json['lastName'] as String? ?? '',
        email: json['email'] as String? ?? '',
      );
}

