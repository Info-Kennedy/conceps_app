import 'package:animate_do/animate_do.dart';
import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/home/view/sections/sections.dart';
import 'package:conceps/src/profile/view/profile_view.dart';
import 'package:flutter/material.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: ColorPalette.background,
      body: _selectedIndex == 3
          ? const ProfileView()
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                const HomeHeaderSection(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const WelcomeSection(),
                        const SizedBox(height: 24),
                        const GameCategoriesSection(),
                        const SizedBox(height: 24),
                        const IplBannerSection(),
                        const SizedBox(height: 28),
                        const EnterWorldSection(),
                        const SizedBox(height: 28),
                        const FantasySportsSection(),
                        const SizedBox(height: 28),
                        const GameCenterSection(),
                        const SizedBox(height: 24),
                        const PromoSection(),
                        const SizedBox(height: 28),
                        const PureLuckSection(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: FadeInUp(
        child: HomeBottomNav(
          selectedIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
        ),
      ),
    );
  }
}
