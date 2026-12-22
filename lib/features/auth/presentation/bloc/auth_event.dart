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

class AuthLogoutRequested extends AuthEvent {
  AuthLogoutRequested({this.onDone});

  /// Called once the tokens are gone, so navigation sees a logged-out session.
  final void Function()? onDone;
}

class AuthForgotPasswordRequested extends AuthEvent {
  const AuthForgotPasswordRequested(this.email, {this.userLogin});
  final String email;
  final String? userLogin;
  @override
  List<Object?> get props => [email, userLogin];
}

/// Clears snackbar/inline feedback so it does not leak to the next screen.
class AuthFeedbackCleared extends AuthEvent {
  const AuthFeedbackCleared();
}

class AuthConfirmResetPasswordRequested extends AuthEvent {
  const AuthConfirmResetPasswordRequested({
    required this.token,
    required this.newPassword,
  });

  final String token;
  final String newPassword;

  @override
  List<Object?> get props => [token, newPassword];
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
