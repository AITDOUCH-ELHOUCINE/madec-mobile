import 'package:flutter_test/flutter_test.dart';
import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';
import 'package:my_madec/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/confirm_reset_password_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/get_plafond_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/login_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/logout_usecase.dart';
import 'package:my_madec/features/auth/domain/usecases/update_profile_usecase.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';

class _CheckAuthStatusUseCase implements CheckAuthStatusUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _LoginUseCase implements LoginUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ForgotPasswordUseCase implements ForgotPasswordUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ConfirmResetPasswordUseCase implements ConfirmResetPasswordUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GetCurrentUserUseCase implements GetCurrentUserUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ChangePasswordUseCase implements ChangePasswordUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UpdateProfileUseCase implements UpdateProfileUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GetPlafondUseCase implements GetPlafondUseCase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Logout implements LogoutUseCase {
  _Logout(this.calls);
  final List<String> calls;

  @override
  Future<void> call() async => calls.add('logout');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AuthBloc _bloc(List<String> calls, Future<void> Function() beforeLogout) {
  return AuthBloc(
    checkAuthStatusUseCase: _CheckAuthStatusUseCase(),
    loginUseCase: _LoginUseCase(),
    logoutUseCase: _Logout(calls),
    forgotPasswordUseCase: _ForgotPasswordUseCase(),
    confirmResetPasswordUseCase: _ConfirmResetPasswordUseCase(),
    getCurrentUserUseCase: _GetCurrentUserUseCase(),
    changePasswordUseCase: _ChangePasswordUseCase(),
    updateProfileUseCase: _UpdateProfileUseCase(),
    getPlafondUseCase: _GetPlafondUseCase(),
    beforeLogout: beforeLogout,
  );
}

const _user = AuthUserEntity(id: 1, matricule: 'TEST');

void main() {
  test('logout unregisters push first and forgets the user', () async {
    final calls = <String>[];
    final bloc = _bloc(calls, () async => calls.add('push'));
    bloc.emit(const AuthState(isAuthenticated: true, user: _user));

    bloc.add(AuthLogoutRequested());
    await bloc.stream.firstWhere((s) => !s.isAuthenticated);

    expect(calls, ['push', 'logout']);
    expect(bloc.state.user, isNull);
    await bloc.close();
  });

  test('a failing push unregistration does not block logout', () async {
    final calls = <String>[];
    final bloc = _bloc(calls, () async => throw Exception('offline'));
    bloc.emit(const AuthState(isAuthenticated: true, user: _user));

    bloc.add(AuthLogoutRequested());
    await bloc.stream.firstWhere((s) => !s.isAuthenticated);

    expect(calls, ['logout']);
    expect(bloc.state.user, isNull);
    await bloc.close();
  });
}
