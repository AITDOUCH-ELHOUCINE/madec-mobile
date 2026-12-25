import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/features/home/presentation/bloc/home_bloc.dart';
import 'package:my_madec/features/home/presentation/bloc/home_event.dart';
import 'package:my_madec/core/di/service_locator.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/theme/app_colors.dart';
import 'package:my_madec/core/theme/app_radius.dart';
import 'package:my_madec/core/theme/app_spacing.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_event.dart';
import 'package:my_madec/features/auth/presentation/bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Ticked by default: after a logout the login screen comes back pre-filled.
  bool _rememberMe = true;
  final TextEditingController _matriculeCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final saved = await ServiceLocator.savedCredentialsService.load();
    if (!mounted || saved == null) return;
    setState(() {
      _matriculeCtrl.text = saved.matricule;
      _rememberMe = true;
    });
  }

  @override
  void dispose() {
    _matriculeCtrl.dispose();
    _passwordCtrl.dispose();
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
                  listener: (context, state) async {
                    if (state.isAuthenticated) {
                      context.read<HomeBloc>().add(const HomeCleared());
                      if (_rememberMe) {
                        await ServiceLocator.savedCredentialsService
                            .saveMatricule(_matriculeCtrl.text.trim());
                      } else {
                        await ServiceLocator.savedCredentialsService.clear();
                      }
                      // Lets the OS password manager offer to save the password
                      // (the app itself never stores it).
                      TextInput.finishAutofillContext(shouldSave: _rememberMe);
                      if (!context.mounted) return;
                      context.go('/home');
                    }
                  },
                  builder: (context, state) {
                    final s = context.s;
                    return AutofillGroup(
                    child: SingleChildScrollView(
                    child: Column(
                    children: [
                      Text(
                        "${s.get('auth_welcome')} 👋",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF252525),
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        s.get('auth_login_subtitle'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          height: 1.375,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _LoginField(
                        hint: s.get('auth_matricule_hint'),
                        controller: _matriculeCtrl,
                        autofillHints: const [AutofillHints.username],
                        keyboardType: TextInputType.text,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _LoginField(
                        hint: s.get('auth_password_hint'),
                        controller: _passwordCtrl,
                        obscureText: true,
                        hasTrailingIcon: true,
                        autofillHints: const [AutofillHints.password],
                      ),
                      if (state.errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: AppColors.error,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  state.errorMessage!,
                                  style: const TextStyle(
                                    color: AppColors.error,
                                    fontSize: 14,
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: state.isLoading
                              ? null
                              : () {
                                  final matricule = _matriculeCtrl.text.trim();
                                  final password = _passwordCtrl.text;
                                  if (matricule.isEmpty || password.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          s.get('auth_enter_credentials'),
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  context.read<AuthBloc>().add(
                                        AuthLoginRequested(
                                          matricule: matricule,
                                          password: password,
                                        ),
                                      );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textOnPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Inter',
                              height: 1.5,
                            ),
                          ),
                          child: state.isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(s.get('auth_login_button')),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          _RememberMeToggle(
                            value: _rememberMe,
                            onChanged: (value) => setState(() => _rememberMe = value),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            s.get('auth_remember_me'),
                            style: TextStyle(
                              color: _rememberMe
                                  ? AppColors.primary
                                  : Colors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: () => context.push('/forgot-password'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF252525),
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Inter',
                              height: 1.5,
                            ),
                          ),
                          child: Text(s.get('auth_forgot_password')),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        s.get('auth_copyright'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                    ),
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

class _LoginField extends StatefulWidget {
  const _LoginField({
    required this.hint,
    required this.controller,
    this.obscureText = false,
    this.hasTrailingIcon = false,
    this.autofillHints,
    this.keyboardType,
  });

  final String hint;
  final TextEditingController controller;
  final bool obscureText;
  final bool hasTrailingIcon;
  final Iterable<String>? autofillHints;
  final TextInputType? keyboardType;

  @override
  State<_LoginField> createState() => _LoginFieldState();
}

class _LoginFieldState extends State<_LoginField> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant _LoginField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
  }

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
        controller: widget.controller,
        obscureText: _obscured,
        autofillHints: widget.autofillHints,
        keyboardType: widget.keyboardType,
        textInputAction:
            widget.obscureText ? TextInputAction.done : TextInputAction.next,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: widget.hint,
          hintStyle: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.5,
            fontFamily: 'Inter',
          ),
          suffixIcon: widget.hasTrailingIcon
              ? IconButton(
                  onPressed: () => setState(() => _obscured = !_obscured),
                  icon: Icon(
                    _obscured
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: const Color(0xFF64748B),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _RememberMeToggle extends StatelessWidget {
  const _RememberMeToggle({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final bgColor = value ? AppColors.primary : const Color(0xFFE2E8F0);

    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(40),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(40),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: value
              ? const Row(
                  key: ValueKey('on'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: DecoratedBox(
                        decoration: BoxDecoration(shape: BoxShape.circle),
                      ),
                    ),
                    SizedBox(width: 2),
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                )
              : const Row(
                  key: ValueKey('off'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    SizedBox(width: 2),
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: DecoratedBox(
                        decoration: BoxDecoration(shape: BoxShape.circle),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
