import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.matricule, required this.password});
  final String matricule;
  final String password;
  @override
  List<Object?> get props => [matricule, password];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthForgotPasswordRequested extends AuthEvent {
  const AuthForgotPasswordRequested(this.email);
  final String email;
  @override
  List<Object?> get props => [email];
}

class AuthUserRefreshRequested extends AuthEvent {}

class AuthChangePasswordRequested extends AuthEvent {
  const AuthChangePasswordRequested({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

class AuthUpdateProfileRequested extends AuthEvent {
  const AuthUpdateProfileRequested({
    this.firstName,
    this.lastName,
    this.phone,
  });

  final String? firstName;
  final String? lastName;
  final String? phone;

  @override
  List<Object?> get props => [firstName, lastName, phone];
}
