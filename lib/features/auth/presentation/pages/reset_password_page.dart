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

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, this.initialToken});

  final String? initialToken;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  late final TextEditingController _tokenCtrl;
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _localError;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _tokenCtrl = TextEditingController(text: widget.initialToken ?? '');
  }

  @override
  void didUpdateWidget(covariant ResetPasswordPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The reset screen can already be open (opened by hand after "forgot password")
    // when the e-mail link arrives: go_router then rebuilds this same State with a new
    // token, and initState does not run again. Copy the new token into the field.
    final token = widget.initialToken?.trim() ?? '';
    if (token.isNotEmpty && token != _tokenCtrl.text.trim()) {
      _tokenCtrl.text = token;
    }
  }

  @override
  void dispose() {
    _tokenCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final token = _tokenCtrl.text.trim();
    final password = _passwordCtrl.text;
    final confirm = _confirmCtrl.text;

    if (token.isEmpty) {
      setState(() => _localError = context.s.get('auth_reset_code_required'));
      return;
    }
    if (password.isEmpty || confirm.isEmpty) {
      setState(() => _localError = context.s.get('auth_reset_fill_all'));
      return;
    }
    if (password.length < 8) {
      setState(() => _localError = context.s.get('auth_reset_password_min'));
      return;
    }
    if (password != confirm) {
      setState(() => _localError = context.s.get('auth_reset_password_mismatch'));
      return;
    }

    setState(() => _localError = null);
    context.read<AuthBloc>().add(
          AuthConfirmResetPasswordRequested(
            token: token,
            newPassword: password,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final fromDeepLink =
        widget.initialToken != null && widget.initialToken!.isNotEmpty;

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
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/login');
                    }
                  },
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
                      prev.infoMessage != next.infoMessage,
                  listener: (context, state) {
                    if (state.infoMessage ==
                        context.s.get('auth_reset_password_success')) {
                      ScaffoldMessenger.of(context).clearSnackBars();
                      context.read<AuthBloc>().add(const AuthFeedbackCleared());
                      context.go('/login');
                    }
                  },
                  builder: (context, state) {
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          Text(
                            s.get('auth_reset_title'),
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
                            fromDeepLink
                                ? s.get('auth_reset_subtitle_link')
                                : s.get('auth_reset_subtitle_code'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 14,
                              fontFamily: 'Inter',
                            ),
                          ),
                          if (state.errorMessage != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            _InlineBanner(
                              message: state.errorMessage!,
                              isError: true,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          if (!fromDeepLink) ...[
                            _Field(
                              controller: _tokenCtrl,
                              hint: s.get('auth_reset_code_hint'),
                              keyboardType: TextInputType.text,
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          _Field(
                            controller: _passwordCtrl,
                            hint: s.get('auth_reset_new_password_hint'),
                            obscure: _obscurePassword,
                            onToggleObscure: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _Field(
                            controller: _confirmCtrl,
                            hint: s.get('auth_reset_confirm_password_hint'),
                            obscure: _obscureConfirm,
                            onToggleObscure: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                          ),
                          if (_localError != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              _localError!,
                              style: const TextStyle(
                                color: Color(0xFFDC2626),
                                fontSize: 13,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: state.isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.textOnPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                ),
                              ),
                              child: state.isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(s.get('auth_reset_submit')),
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

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    this.obscure,
    this.onToggleObscure,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final bool? obscure;
  final VoidCallback? onToggleObscure;
  final TextInputType? keyboardType;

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
        obscureText: obscure ?? false,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          suffixIcon: onToggleObscure == null
              ? null
              : IconButton(
                  onPressed: onToggleObscure,
                  icon: Icon(
                    (obscure ?? false)
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: const Color(0xFF64748B),
                  ),
                ),
        ),
      ),
    );
  }
}

class _InlineBanner extends StatelessWidget {
  const _InlineBanner({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError ? const Color(0xFFDC2626) : AppColors.primary;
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
