import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/common/model/model.dart';
import 'package:conceps/src/common/widgets/favorite_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';

class GameView extends StatelessWidget {
  final GameModel game;
  const GameView({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorPalette.background,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(context),
              SliverToBoxAdapter(
                child: FadeInUp(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMainInfo(context),
                        const SizedBox(height: 32),
                        _buildStatRow(),
                        const SizedBox(height: 40),
                        _buildSectionTitle("INTELLIGENCE REPORT"),
                        const SizedBox(height: 16),
                        Text(
                          game.shortDescription,
                          style: const TextStyle(
                            fontSize: 16,
                            color: ColorPalette.textSecondary,
                            height: 1.6,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 40),
                        _buildSectionTitle("MISSION INTEL"),
                        const SizedBox(height: 8),
                        _buildIntelRow("PUBLISHER", game.publisher),
                        _buildIntelRow("DEVELOPER", game.developer),
                        _buildIntelRow("RELEASE DATE", game.releaseDate),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          _buildBottomAction(context),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 400,
      pinned: true,
      stretch: true,
      backgroundColor: ColorPalette.primary,
      leading: FadeInLeft(
        child: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => context.pop(),
          style: IconButton.styleFrom(
            backgroundColor: Colors.black.withValues(alpha: 0.2),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'game-${game.id}',
              child: Image.network(
                game.thumbnail.replaceFirst('thumbnail', 'background'),
                fit: BoxFit.cover,
                errorBuilder: (context, _, __) =>
                    Image.network(game.thumbnail, fit: BoxFit.cover),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.3),
                    Colors.transparent,
                    ColorPalette.background,
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainInfo(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                game.genre.toUpperCase(),
                style: const TextStyle(
                  color: ColorPalette.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                game.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: ColorPalette.textPrimary,
                  letterSpacing: -1,
                  fontSize: 32,
                ),
              ),
            ],
          ),
        ),
        FavoriteButton(game: game, size: 28),
      ],
    );
  }

  Widget _buildStatRow() {
    return Row(
      children: [
        _buildStatItem(Icons.star_rounded, "4.8", "RATING", Colors.amber),
        const SizedBox(width: 16),
        _buildStatItem(
          Icons.bolt_rounded,
          "PRO",
          "STATUS",
          ColorPalette.secondary,
        ),
        const SizedBox(width: 16),
        _buildStatItem(
          Icons.language_rounded,
          "GLOBAL",
          "REGION",
          ColorPalette.accent,
        ),
      ],
    );
  }

  Widget _buildStatItem(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: ColorPalette.black(0.02), blurRadius: 10),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: ColorPalette.textPrimary,
                fontSize: 16,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: ColorPalette.textTertiary,
                fontSize: 8,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: ColorPalette.textPrimary,
        fontWeight: FontWeight.w900,
        fontSize: 12,
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildIntelRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: ColorPalette.textTertiary,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: ColorPalette.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: FadeInUp(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: ColorPalette.black(0.05))),
          ),
          child: Container(
            height: 64,
            width: double.infinity,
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
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                "START MISSION",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
