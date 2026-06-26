import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_madec/core/theme/app_colors.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _logoController;
  late final Animation<double> _logoOffsetY;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _logoOffsetY = Tween<double>(begin: 0, end: -220).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOutCubic),
    );
    _startSequence();
  }

  Future<void> _startSequence() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    await _logoController.forward();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  void dispose() {
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        color: AppColors.primary,
        child: Stack(
          children: [
            Positioned(
              top: -100,
              right: -100,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 75, sigmaY: 75),
                child: Container(
                  width: 228,
                  height: 228,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.20),
                        blurRadius: 300,
                        offset: Offset(300, 300),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -120,
              left: -120,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 75, sigmaY: 75),
                child: Container(
                  width: 228,
                  height: 228,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(9999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.20),
                        blurRadius: 300,
                        offset: Offset(300, 300),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Center(
              child: AnimatedBuilder(
                animation: _logoOffsetY,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _logoOffsetY.value),
                    child: child,
                  );
                },
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 170,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
