import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: "EPIC DISCOVERY",
      subtitle: "UNLEASH THE POWER",
      description:
          "Dive into a curated universe of elite titles. From indie gems to AAA blockbusters.",
      icon: Icons.auto_awesome_rounded,
      color: ColorPalette.primary,
    ),
    OnboardingData(
      title: "ELITE PROGRESS",
      subtitle: "RANK UP YOUR GAME",
      description:
          "Track your legacy across platforms. Metrics that matter, analytics that inspire.",
      icon: Icons.query_stats_rounded,
      color: ColorPalette.secondary,
    ),
    OnboardingData(
      title: "UNITY HUB",
      subtitle: "CONNECT WITH LEGENDS",
      description:
          "A sanctuary for the world's most passionate gamers. Share, grow, and conquer.",
      icon: Icons.groups_3_rounded,
      color: ColorPalette.accent,
    ),
    OnboardingData(
      title: "PREMIUM ACCESS",
      subtitle: "BEYOND THE LIMITS",
      description:
          "Exclusive early access, premium rewards, and a gaming experience redefined.",
      icon: Icons.workspace_premium_rounded,
      color: ColorPalette.primary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorPalette.background,
      body: Stack(
        children: [
          ColorPalette.buildLuxGlow(
            Alignment.bottomRight,
            _pages[_currentPage].color.withValues(alpha: 0.15),
          ),
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              return _OnboardingPage(
                data: _pages[index],
                isLast: index == _pages.length - 1,
              );
            },
          ),
          Positioned(
            bottom: 60,
            left: 30,
            right: 30,
            child: FadeInUp(
              child: Column(
                children: [
                  _buildPageIndicator(),
                  const SizedBox(height: 48),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _pages.length,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 6,
          width: _currentPage == index ? 32 : 12,
          decoration: BoxDecoration(
            gradient: _currentPage == index
                ? ColorPalette.accentGradient
                : null,
            color: _currentPage == index ? null : ColorPalette.black(0.1),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        if (_currentPage < _pages.length - 1)
          Expanded(
            child: TextButton(
              onPressed: () => context.goNamed(RouteNames.login),
              child: const Text(
                "SKIP",
                style: TextStyle(
                  color: ColorPalette.textTertiary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        Expanded(
          flex: 2,
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              gradient: ColorPalette.accentGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: ColorPalette.primary.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () {
                if (_currentPage == _pages.length - 1) {
                  context.goNamed(RouteNames.login);
                } else {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.fastOutSlowIn,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                _currentPage == _pages.length - 1 ? "ENTER HUB" : "NEXT LEVEL",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingData data;
  final bool isLast;

  const _OnboardingPage({required this.data, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FadeInDown(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: data.color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                ),
                Icon(data.icon, size: 80, color: data.color),
              ],
            ),
          ),
          const SizedBox(height: 60),
          FadeIn(
            delay: const Duration(milliseconds: 300),
            child: Text(
              data.subtitle,
              style: TextStyle(
                color: data.color,
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: 4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: Text(
              data.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 32,
                letterSpacing: -1,
                color: ColorPalette.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 24),
          FadeInUp(
            delay: const Duration(milliseconds: 500),
            child: Text(
              data.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: ColorPalette.textSecondary,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color color;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.color,
  });
}
