import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const int _pageCount = 3;
  static const String _title = 'Play Smart. Win Real Money.';
  static const String _description =
      'Pick your favorite game, enter the contest, and place your bet with confidence. Simple, fast, and secure.';

  /// Page 1: 3x3 collage — Figma order: row1 lotto, jockey, tennis | row2 dice/cards, soccer, horses | row3 roulette, cricket, stadium.
  static const List<String> _collageAssets = [
    'assets/images/onboarding/onboarding_slide_1.jpg',
    'assets/images/onboarding/onboarding_slide_2.jpg',
    'assets/images/onboarding/onboarding_slide_3.jpg',
    'assets/images/onboarding/onboarding_slide_4.jpg',
    'assets/images/onboarding/onboarding_slide_5.jpg',
    'assets/images/onboarding/onboarding_slide_6.jpg',
    'assets/images/onboarding/onboarding_slide_7.jpg',
    'assets/images/onboarding/onboarding_horse_racing.jpg',
    'assets/images/onboarding/onboarding_athlete_olympic.jpg',
  ];
  static const String _heroHorseRacing =
      'assets/images/onboarding/onboarding_horse_racing.jpg';
  static const String _heroAthlete =
      'assets/images/onboarding/onboarding_athlete_olympic.jpg';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorPalette.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pageCount,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) => _OnboardingPageContent(
                  pageIndex: index,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: Column(
                children: [
                  _buildPageIndicator(),
                  const SizedBox(height: 24),
                  _buildNextButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: List.generate(
        _pageCount,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 6,
          width: _currentPage == index ? 24 : 6,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: _currentPage == index
                ? Colors.white
                : Colors.transparent,
            border: Border.all(
              color: _currentPage == index
                  ? Colors.white
                  : Colors.white54,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (_currentPage == _pageCount - 1) {
              context.goNamed(RouteNames.login);
            } else {
              _pageController.nextPage(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
              );
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFDFC55C),
                  Color(0xFFE8D88A),
                ],
              ),
            ),
            child: Center(
              child: Text(
                'Next',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageContent extends StatelessWidget {
  final int pageIndex;

  const _OnboardingPageContent({required this.pageIndex});

  @override
  Widget build(BuildContext context) {
    final imageHeight = MediaQuery.of(context).size.height * 0.58;
    final isHero = pageIndex != 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: imageHeight,
          child: isHero
              ? _buildHeroImage(
                  pageIndex == 1
                      ? _OnboardingViewState._heroHorseRacing
                      : _OnboardingViewState._heroAthlete,
                )
              : _buildCollage(context, imageHeight),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _OnboardingViewState._title,
                textAlign: TextAlign.left,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: ColorPalette.textPrimary,
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _OnboardingViewState._description,
                textAlign: TextAlign.left,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: ColorPalette.textSecondary,
                  height: 1.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Figma-style: 3 rows, variable column widths (narrow right = peek-through), generous row spacing, rounded corners.
  Widget _buildCollage(BuildContext context, double imageHeight) {
    const horizontalSpacing = 16.0;
    const verticalSpacing = 24.0;
    final width = MediaQuery.sizeOf(context).width;
    final gridWidth = width * 1.18;
    final contentHeight = imageHeight - verticalSpacing * 2;
    final rowHeight = contentHeight / 3;
    final topCropOffset = 0.2 * rowHeight;
    final totalHeight = (rowHeight * 3 + verticalSpacing * 2).clamp(0.0, imageHeight);
    const leftFlex = 1.0;
    const centerFlex = 1.2;
    const rightFlex = 0.75;
    final totalFlex = leftFlex + centerFlex + rightFlex;
    final cellWidth = (gridWidth - horizontalSpacing * 2) / totalFlex;

    Widget cell(int index) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.asset(
          _OnboardingViewState._collageAssets[index],
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, __, ___) => Container(
            color: ColorPalette.surfaceDark,
            child: const Icon(
              Icons.image_not_supported_outlined,
              color: ColorPalette.textTertiary,
            ),
          ),
        ),
      );
    }

    Widget buildRow(int rowIndex) {
      final start = rowIndex * 3;
      return SizedBox(
        height: rowHeight,
        child: Row(
          children: [
            SizedBox(width: cellWidth * leftFlex, child: cell(start)),
            SizedBox(width: horizontalSpacing),
            SizedBox(width: cellWidth * centerFlex, child: cell(start + 1)),
            SizedBox(width: horizontalSpacing),
            SizedBox(width: cellWidth * rightFlex, child: cell(start + 2)),
          ],
        ),
      );
    }

    return ClipRect(
      child: OverflowBox(
        minWidth: 0,
        maxWidth: gridWidth,
        minHeight: 0,
        maxHeight: totalHeight,
        alignment: Alignment.center,
        child: Transform.translate(
          offset: Offset(0, -topCropOffset),
          child: SizedBox(
            width: gridWidth,
            height: totalHeight,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                buildRow(0),
                SizedBox(height: verticalSpacing),
                buildRow(1),
                SizedBox(height: verticalSpacing),
                buildRow(2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Full-bleed hero image with bottom fade into dark background (Figma).
  Widget _buildHeroImage(String assetPath) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          assetPath,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, __, ___) => Container(
            color: ColorPalette.surfaceDark,
            child: const Icon(
              Icons.image_not_supported_outlined,
              color: ColorPalette.textTertiary,
              size: 48,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 120,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  ColorPalette.background,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
