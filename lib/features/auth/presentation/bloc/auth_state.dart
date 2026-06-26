import 'package:equatable/equatable.dart';
import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';

class AuthState extends Equatable {
  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.errorMessage,
    this.infoMessage,
  });

  final bool isLoading;
  final bool isAuthenticated;
  final AuthUserEntity? user;
  final String? errorMessage;
  final String? infoMessage;

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    AuthUserEntity? user,
    String? errorMessage,
    String? infoMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      errorMessage: errorMessage,
      infoMessage: infoMessage,
    );
  }

  @override
  List<Object?> get props =>
      [isLoading, isAuthenticated, user, errorMessage, infoMessage];
}
