import 'package:animate_do/animate_do.dart';
import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:conceps/src/home/data/home_mock_data.dart';
import 'package:conceps/src/home/view/sections/banner_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EnterWorldSection extends StatelessWidget {
  const EnterWorldSection({super.key});

  void _navigateToCategory(BuildContext context, String categoryId) {
    context.push('${RouteNames.categoryDetail}/$categoryId');
  }

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Center(
              child: Text(
                HomeMockData.enterWorldTitle,
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: ColorPalette.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _navigateToCategory(context, 'rummy'),
              child: BannerImageWidget(
                path: HomeMockData.enterWorldMainBanner,
                height: 140,
                topLeftLabel: HomeMockData.enterWorldMainBannerLabel,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _navigateToCategory(context, 'cricket'),
                    child: BannerImageWidget(
                      path: HomeMockData.enterWorldCricket,
                      height: 100,
                      label: 'CRICKET',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _navigateToCategory(context, 'lottery'),
                    child: BannerImageWidget(
                      path: HomeMockData.enterWorldLottery,
                      height: 100,
                      label: 'LOTTERY',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _navigateToCategory(context, 'horse_racing'),
              child: BannerImageWidget(
                path: HomeMockData.enterWorldHorseRacing,
                height: 100,
                label: 'Horse Racing',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
