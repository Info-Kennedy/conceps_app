import 'package:conceps/src/home/data/home_mock_data.dart';
import 'package:flutter/material.dart';

class GameCenterSection extends StatelessWidget {
  const GameCenterSection({super.key});

  @override
  Widget build(BuildContext context) {
    const goldColor = Color(0xFFE6CD7D);
    const taglineColor = Color(0xFFD4D4D4);
    const cardRadius = 14.0;
    const gridSpacing = 12.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            HomeMockData.gameCenterTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              fontStyle: FontStyle.italic,
              color: goldColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            HomeMockData.gameCenterTagline,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: taglineColor,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: gridSpacing,
            crossAxisSpacing: gridSpacing,
            childAspectRatio: 1.5,
            children: HomeMockData.gameCenterItems.map((item) {
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(cardRadius),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    decoration: BoxDecoration(
                      color: goldColor,
                      borderRadius: BorderRadius.circular(cardRadius),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      item.label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
