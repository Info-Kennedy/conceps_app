import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:async';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  int _currentStage = 0;

  final List<String> _messages = [
    'LOADING ASSETS',
    'CONNECTING HUB',
    'PREPARING INTEL',
    'MISSION READY',
  ];

  @override
  void initState() {
    super.initState();
    _startSplashSequence();
  }

  Future<void> _startSplashSequence() async {
    for (int i = 0; i < 4; i++) {
      if (!mounted) return;
      setState(() => _currentStage = i);
      await Future.delayed(const Duration(milliseconds: 800));
    }
    if (!mounted) return;

    // Route based on auth state
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      context.goNamed(RouteNames.dashboard);
    } else {
      context.goNamed(RouteNames.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorPalette.background,
      body: Stack(
        children: [
          ColorPalette.buildLuxGlow(
            Alignment.topLeft,
            ColorPalette.primaryGlow,
          ),
          ColorPalette.buildLuxGlow(
            Alignment.bottomRight,
            ColorPalette.secondaryGlow,
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FadeInDown(
                  duration: const Duration(seconds: 1),
                  child: ZoomIn(
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: ColorPalette.primary.withValues(alpha: 0.1),
                            blurRadius: 60,
                            spreadRadius: 20,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Pulse(
                          infinite: true,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: const BoxDecoration(
                              gradient: ColorPalette.accentGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.sports_esports_rounded,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                FadeInUp(
                  duration: const Duration(seconds: 1),
                  child: const Column(
                    children: [
                      Text(
                        'CONCEPS',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 48,
                          letterSpacing: 12,
                          color: ColorPalette.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'PREMIUM GAMING HUB',
                        style: TextStyle(
                          color: ColorPalette.primary,
                          letterSpacing: 6,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
                _buildLoadingBar(),
                const SizedBox(height: 24),
                FadeIn(
                  key: ValueKey(_currentStage),
                  child: Text(
                    _messages[_currentStage],
                    style: const TextStyle(
                      color: ColorPalette.textTertiary,
                      letterSpacing: 3,
                      fontWeight: FontWeight.w800,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingBar() {
    return Container(
      width: 240,
      height: 4,
      decoration: BoxDecoration(
        color: ColorPalette.black(0.05),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            width: 240 * ((_currentStage + 1) / 4),
            decoration: BoxDecoration(
              gradient: ColorPalette.accentGradient,
              borderRadius: BorderRadius.circular(2),
              boxShadow: [
                BoxShadow(
                  color: ColorPalette.primary.withValues(alpha: 0.3),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
