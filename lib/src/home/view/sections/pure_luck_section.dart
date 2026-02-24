import 'package:animate_do/animate_do.dart';
import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/home/data/home_mock_data.dart';
import 'package:flutter/material.dart';

class PureLuckSection extends StatelessWidget {
  const PureLuckSection({super.key});

  @override
  Widget build(BuildContext context) {
    const goldColor = Color(0xFFE6CD7D);
    const taglineColor = Color(0xFFD4D4D4);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            HomeMockData.pureLuckTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: goldColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            HomeMockData.pureLuckTagline,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: taglineColor,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemCount: HomeMockData.pureLuckGames.length,
            itemBuilder: (context, index) {
              final game = HomeMockData.pureLuckGames[index];
              return FadeInUp(
                delay: Duration(milliseconds: index * 30),
                child: _PureLuckCard(game: game, gameNumber: index + 1),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PureLuckCard extends StatelessWidget {
  const _PureLuckCard({required this.game, required this.gameNumber});

  final PureLuckGame game;
  final int gameNumber;

  @override
  Widget build(BuildContext context) {
    const goldColor = Color(0xFFE6CD7D);
    const cardRadius = 12.0;
    const borderWidth = 1.5;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(cardRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(cardRadius),
                border: Border.all(color: goldColor, width: borderWidth),
                boxShadow: [
                  BoxShadow(
                    color: goldColor.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(cardRadius - 0.5),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: Image.asset(
                        game.imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, Object? e, StackTrace? st) => Container(
                          color: ColorPalette.surfaceDark,
                          child: const Icon(
                            Icons.casino_rounded,
                            color: goldColor,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                    if (game.categoryBanner != null)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E3A5F),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            game.categoryBanner!,
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.75),
                          ],
                        ),
                      ),
                      child: Text(
                        game.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 9,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Game ${gameNumber.toString().padLeft(2, '0')}',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
