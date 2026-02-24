import 'package:animate_do/animate_do.dart';
import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/home/data/home_mock_data.dart';
import 'package:flutter/material.dart';

class WelcomeSection extends StatelessWidget {
  const WelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInLeft(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        color: ColorPalette.primary,
                        height: 1.25,
                      ),
                      children: [
                        TextSpan(
                          text: '${HomeMockData.welcomeLine1}\n',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 24,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        TextSpan(
                          text: HomeMockData.welcomeLine2,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 24,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  HomeMockData.welcomeSubtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: ColorPalette.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  HomeMockData.welcomeDisclaimer,
                  style: const TextStyle(
                    fontSize: 8,
                    fontStyle: FontStyle.italic,
                    color: ColorPalette.textPrimary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          FadeInRight(
            child: SizedBox(
              width: 72,
              height: 72,
              child: Image.asset(
                HomeMockData.gbLogoPath,
                fit: BoxFit.contain,
                errorBuilder: (_, Object? e, StackTrace? st) => Container(
                  decoration: const BoxDecoration(
                    color: ColorPalette.surface,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'GB',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      fontStyle: FontStyle.italic,
                      color: ColorPalette.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
