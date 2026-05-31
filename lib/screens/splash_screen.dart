import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../constants/app_colors.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2600));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // ── Logo image ──────────────────────────────────────────────────
              LayoutBuilder(
                builder: (ctx, constraints) {
                  final maxW = MediaQuery.of(ctx).size.width * 0.82;
                  return Image.asset(
                    'assets/images/logo.png',
                    width: maxW,
                    fit: BoxFit.contain,
                  );
                },
              )
                  .animate()
                  .scale(
                    begin: const Offset(0.6, 0.6),
                    end:   const Offset(1.0, 1.0),
                    curve: Curves.elasticOut,
                    duration: 900.ms,
                  )
                  .fadeIn(duration: 500.ms),

              const Spacer(flex: 2),

              // ── Loading indicator ────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  )
                      .animate(delay: Duration(milliseconds: 700 + i * 150))
                      .scale(
                        begin: const Offset(0.3, 0.3),
                        end:   const Offset(1.0, 1.0),
                        curve: Curves.elasticOut,
                        duration: 400.ms,
                      )
                      .then()
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scaleY(
                        begin: 1,
                        end: 0.5,
                        duration: 600.ms,
                        curve: Curves.easeInOut,
                      );
                }),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
