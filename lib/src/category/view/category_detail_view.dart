import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/common/widgets/wallet_button.dart';
import 'package:conceps/src/home/data/home_mock_data.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Detail page for Enter the World of GB categories (Rummy, Cricket, Lottery, Horse Racing).
/// Layout matches the Cricket screen: GB header, section title, content card.
class CategoryDetailView extends StatelessWidget {
  const CategoryDetailView({
    super.key,
    required this.categoryId,
  });

  final String categoryId;

  static const _categoryTitles = {
    'rummy': 'Rummy',
    'cricket': 'Cricket',
    'lottery': 'Lottery',
    'horse_racing': 'Horse Racing',
  };

  static const _categoryImages = {
    'rummy': 'assets/images/home/home_rummy_banner.png',
    'cricket': 'assets/images/home/home_cricket.jpg',
    'lottery': 'assets/images/home/home_misc_1.jpg',
    'horse_racing': 'assets/images/home/home_horse_racing.jpg',
  };

  String get _title =>
      _categoryTitles[categoryId] ?? categoryId.replaceAll('_', ' ').toUpperCase();

  String get _bannerAsset =>
      _categoryImages[categoryId] ?? 'assets/images/home/home_cricket.jpg';

  @override
  Widget build(BuildContext context) {
    final isCricket = categoryId == 'cricket';
    return Scaffold(
      backgroundColor: ColorPalette.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: ColorPalette.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        title: SizedBox(
          height: 36,
          child: Image.asset(
            HomeMockData.gbLogoPath,
            fit: BoxFit.contain,
            errorBuilder: (_, Object? e, StackTrace? st) => const Text(
              'GB',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: ColorPalette.primary,
              ),
            ),
          ),
        ),
        centerTitle: true,
        backgroundColor: ColorPalette.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: WalletButton(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Text(
              _title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: ColorPalette.primary,
              ),
            ),
            const SizedBox(height: 20),
            _buildEventCard(context, isCricket),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, bool isCricket) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Image.asset(
              _bannerAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, Object? e, StackTrace? st) => Container(
                color: ColorPalette.surfaceDark,
                child: const Icon(Icons.image, color: ColorPalette.primary, size: 48),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.85)],
              ),
            ),
            child: isCricket ? _buildCricketOverlay() : _buildGenericOverlay(),
          ),
        ],
      ),
    );
  }

  Widget _buildCricketOverlay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: ColorPalette.primary.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'T20',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: Colors.black87,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "ICC MEN'S T20 WORLD CUP INDIA & SRI LANKA 2026",
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: Colors.white,
                  letterSpacing: 0.3,
                  height: 1.25,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'INDIA & SRI LANKA',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: ColorPalette.primary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '07 FEB - 08 MAR',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildGenericOverlay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _title.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Explore games & events',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }
}
