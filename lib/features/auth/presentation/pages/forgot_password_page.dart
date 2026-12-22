import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_radius.dart';
import 'package:my_madec/core/theme/app_spacing.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailCtrl = TextEditingController();
  final _loginCtrl = TextEditingController();
  late final AuthBloc _authBloc;

  /// The address for which the server asked for a login (shared by several accounts).
  String? _sharedEmail;

  bool get _needsLogin => _sharedEmail == _emailCtrl.text.trim();

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void initState() {
    super.initState();
    // Don't show a login error here, nor leave ours on the login screen.
    _authBloc = context.read<AuthBloc>()..add(const AuthFeedbackCleared());
  }

  @override
  void dispose() {
    if (!_authBloc.isClosed) _authBloc.add(const AuthFeedbackCleared());
    _emailCtrl.dispose();
    _loginCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bgimageLogin.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 50,
              left: 12,
              child: SafeArea(
                child: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),
            Positioned(
              top: 105,
              left: 0,
              right: 0,
              child: Center(
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 249,
                  height: 80,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 248,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: BlocConsumer<AuthBloc, AuthState>(
                  listenWhen: (prev, next) =>
                      prev.infoMessage != next.infoMessage ||
                      prev.errorMessage != next.errorMessage,
                  listener: (context, state) {
                    if (state.infoMessage ==
                        context.s.get('auth_reset_email_sent')) {
                      ScaffoldMessenger.of(context).clearSnackBars();
                      context.read<AuthBloc>().add(const AuthFeedbackCleared());
                      context.push('/reset-password');
                    } else if (state.infoMessage ==
                        context.s.get('auth_reset_need_login')) {
                      context.read<AuthBloc>().add(const AuthFeedbackCleared());
                      setState(() => _sharedEmail = _emailCtrl.text.trim());
                    }
                  },
                  builder: (context, state) {
                    final s = context.s;
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          Text(
                            s.get('auth_forgot_title'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF252525),
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Inter',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            s.get('auth_forgot_subtitle'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 14,
                              fontFamily: 'Inter',
                            ),
                          ),
                          if (state.errorMessage != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            _InlineMessage(
                              message: state.errorMessage!,
                              isError: true,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          _EmailField(
                            controller: _emailCtrl,
                            // Editing the address hides the login field again.
                            onChanged: (_) => setState(() {}),
                          ),
                          if (_needsLogin) ...[
                            const SizedBox(height: AppSpacing.md),
                            _InlineMessage(
                              message: s.get('auth_reset_need_login'),
                              isError: false,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _LoginField(controller: _loginCtrl),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: state.isLoading
                                  ? null
                                  : () {
                                      final email = _emailCtrl.text.trim();
                                      if (!_emailPattern.hasMatch(email)) {
                                        ScaffoldMessenger.of(context)
                                          ..clearSnackBars()
                                          ..showSnackBar(SnackBar(
                                            content: Text(s.get(email.isEmpty
                                                ? 'auth_enter_email'
                                                : 'auth_invalid_email')),
                                          ));
                                        return;
                                      }
                                      final login = _loginCtrl.text.trim();
                                      if (_needsLogin && login.isEmpty) {
                                        ScaffoldMessenger.of(context)
                                          ..clearSnackBars()
                                          ..showSnackBar(SnackBar(
                                            content: Text(
                                                s.get('auth_reset_need_login')),
                                          ));
                                        return;
                                      }
                                      context.read<AuthBloc>().add(
                                            AuthForgotPasswordRequested(
                                              email,
                                              userLogin:
                                                  _needsLogin ? login : null,
                                            ),
                                          );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.textOnPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppRadius.md),
                                ),
                              ),
                              child: state.isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : Text(s.get('common_send')),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmailField extends StatelessWidget {
  const _EmailField({required this.controller, this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: context.s.get('auth_email_placeholder'),
        ),
      ),
    );
  }
}

class _LoginField extends StatelessWidget {
  const _LoginField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: controller,
        autocorrect: false,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: context.s.get('auth_matricule_hint'),
        ),
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.error : AppColors.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
