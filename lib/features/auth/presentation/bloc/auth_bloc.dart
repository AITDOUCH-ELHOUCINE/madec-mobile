import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_madec/core/l10n/app_strings.dart';
import 'package:my_madec/core/network/api_error_mapper.dart';
import 'package:my_madec/core/services/cart_service.dart';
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
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required CheckAuthStatusUseCase checkAuthStatusUseCase,
    required LoginUseCase loginUseCase,
    required LogoutUseCase logoutUseCase,
    required ForgotPasswordUseCase forgotPasswordUseCase,
    required ConfirmResetPasswordUseCase confirmResetPasswordUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required ChangePasswordUseCase changePasswordUseCase,
    required UpdateProfileUseCase updateProfileUseCase,
    required GetPlafondUseCase getPlafondUseCase,
    Future<void> Function()? beforeLogout,
  })  : _beforeLogout = beforeLogout,
        _checkAuthStatusUseCase = checkAuthStatusUseCase,
        _loginUseCase = loginUseCase,
        _logoutUseCase = logoutUseCase,
        _forgotPasswordUseCase = forgotPasswordUseCase,
        _confirmResetPasswordUseCase = confirmResetPasswordUseCase,
        _getCurrentUserUseCase = getCurrentUserUseCase,
        _changePasswordUseCase = changePasswordUseCase,
        _updateProfileUseCase = updateProfileUseCase,
        _getPlafondUseCase = getPlafondUseCase,
        super(const AuthState()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthLoginRequested>(_onLogin);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthForgotPasswordRequested>(_onForgotPassword);
    on<AuthConfirmResetPasswordRequested>(_onConfirmResetPassword);
    on<AuthFeedbackCleared>(_onFeedbackCleared);
    on<AuthUserRefreshRequested>(_onUserRefresh);
    on<AuthChangePasswordRequested>(_onChangePassword);
    on<AuthUpdateProfileRequested>(_onUpdateProfile);
  }

  /// Runs while the session is still valid (push token unregistration).
  final Future<void> Function()? _beforeLogout;
  final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final ForgotPasswordUseCase _forgotPasswordUseCase;
  final ConfirmResetPasswordUseCase _confirmResetPasswordUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final ChangePasswordUseCase _changePasswordUseCase;
  final UpdateProfileUseCase _updateProfileUseCase;
  final GetPlafondUseCase _getPlafondUseCase;

  Future<void> _syncPlafond({AuthUserEntity? fallbackUser}) async {
    try {
      // Source of truth: GET /users/me/plafond
      // remaining = solde = max(0, plafond_mensuel - spent_this_month)
      // plafond_mensuel null → unlimited (remaining null)
      final plafond = await _getPlafondUseCase();
      CartService.instance.setPlafond(
        remaining: plafond.remaining,
        mensuel: plafond.plafondMensuel,
        spent: plafond.spentThisMonth,
        overwrite: true,
      );
    } catch (_) {
      final mensuel = fallbackUser?.plafondMensuel;
      if (mensuel != null) {
        CartService.instance.setPlafond(
          remaining: mensuel,
          mensuel: mensuel,
          overwrite: true,
        );
      }
    }
  }

  Future<void> _onCheck(AuthCheckRequested event, Emitter<AuthState> emit) async {
    final ok = await _checkAuthStatusUseCase();
    if (!ok) {
      // A fresh state: copyWith(user: null) would keep the previous user.
      emit(const AuthState());
      return;
    }
    final user = await _getCurrentUserUseCase();
    await _syncPlafond(fallbackUser: user);
    emit(state.copyWith(isAuthenticated: true, user: user));
  }

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final user = await _loginUseCase(
        matricule: event.matricule,
        password: event.password,
      );
      // Seed header immediately so solde is visible before plafond API returns.
      if (user.plafondMensuel != null) {
        CartService.instance.setPlafond(
          remaining: user.plafondMensuel,
          mensuel: user.plafondMensuel,
          overwrite: true,
        );
      }
      await _syncPlafond(fallbackUser: user);
      emit(state.copyWith(isLoading: false, isAuthenticated: true, user: user));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    try {
      await _beforeLogout?.call().timeout(const Duration(seconds: 5));
    } catch (_) {
      // Offline: the local logout must still happen.
    }
    await _logoutUseCase();
    CartService.instance.setPlafond(clear: true);
    // A fresh state: copyWith(user: null) would keep the previous user.
    emit(const AuthState());
    event.onDone?.call();
  }

  Future<void> _onUserRefresh(
    AuthUserRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    final user = await _getCurrentUserUseCase();
    if (user != null) {
      await _syncPlafond(fallbackUser: user);
      emit(state.copyWith(user: user, isAuthenticated: true));
    }
  }

  Future<void> _onUpdateProfile(
    AuthUpdateProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null, infoMessage: null));
    try {
      final user = await _updateProfileUseCase(
        firstName: event.firstName,
        lastName: event.lastName,
        phone: event.phone,
      );
      emit(state.copyWith(
        isLoading: false,
        user: user,
        infoMessage: AppStrings.I.get('auth_profile_updated'),
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }

  Future<void> _onChangePassword(
    AuthChangePasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null, infoMessage: null));
    try {
      await _changePasswordUseCase(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      emit(
        state.copyWith(
          isLoading: false,
          infoMessage: AppStrings.I.get('auth_password_changed'),
        ),
      );
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }

  void _onFeedbackCleared(
    AuthFeedbackCleared event,
    Emitter<AuthState> emit,
  ) {
    if (state.errorMessage == null && state.infoMessage == null) return;
    emit(state.copyWith(errorMessage: null, infoMessage: null));
  }

  Future<void> _onForgotPassword(
    AuthForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null, infoMessage: null));
    try {
      final needsLogin = await _forgotPasswordUseCase(
        event.email,
        userLogin: event.userLogin,
      );
      emit(
        state.copyWith(
          isLoading: false,
          infoMessage: AppStrings.I.get(
            needsLogin ? 'auth_reset_need_login' : 'auth_reset_email_sent',
          ),
        ),
      );
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }

  Future<void> _onConfirmResetPassword(
    AuthConfirmResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null, infoMessage: null));
    try {
      await _confirmResetPasswordUseCase(
        token: event.token,
        newPassword: event.newPassword,
      );
      emit(
        state.copyWith(
          isLoading: false,
          infoMessage: AppStrings.I.get('auth_reset_password_success'),
        ),
      );
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: ApiErrorMapper.fromException(e),
      ));
    }
  }
}
