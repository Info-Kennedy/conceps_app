import 'package:conceps/src/apps/route_name.dart';
import 'package:conceps/src/home/bloc/home_bloc.dart';
import 'package:conceps/src/home/bloc/home_event.dart';
import 'package:conceps/src/home/bloc/home_state.dart';
import 'package:conceps/src/home/repo/home_repo.dart';
import 'package:conceps/src/common/model/model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import 'package:conceps/src/common/services/platform_service.dart';
import 'package:conceps/src/common/services/firestore_service.dart';
import 'package:conceps/src/common/widgets/game_card.dart';
import 'package:conceps/src/common/widgets/loading_skeleton.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'package:conceps/src/apps/color_palette.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String _batteryLevel = "Unknown";
  BatteryState _batteryState = BatteryState.unknown;
  late StreamSubscription<BatteryState> _batterySubscription;
  final BatteryService _batteryService = BatteryService();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _getBatteryLevel();
    _batterySubscription = _batteryService.batteryStateStream.listen((
      BatteryState state,
    ) {
      if (mounted) {
        setState(() => _batteryState = state);
        _getBatteryLevel();
      }
    });
  }

  @override
  void dispose() {
    _batterySubscription.cancel();
    super.dispose();
  }

  Future<void> _getBatteryLevel() async {
    final level = await _batteryService.getBatteryLevel();
    if (mounted) setState(() => _batteryLevel = level);
  }

  IconData _getBatteryIcon() {
    if (_batteryState == BatteryState.charging) {
      return Icons.battery_charging_full;
    }
    final int? level = int.tryParse(_batteryLevel.replaceAll('%', ''));
    if (level == null) return Icons.battery_unknown;
    if (level <= 15) return Icons.battery_alert;
    if (level <= 30) return Icons.battery_3_bar;
    if (level <= 50) return Icons.battery_4_bar;
    if (level <= 80) return Icons.battery_5_bar;
    return Icons.battery_full;
  }

  Color _getBatteryColor() {
    if (_batteryState == BatteryState.charging) return Colors.blue;
    final int? level = int.tryParse(_batteryLevel.replaceAll('%', ''));
    if (level == null) return Colors.grey;
    if (level <= 15) return Colors.red;
    if (level <= 30) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          HomeBloc(repository: HomeRepo())..add(const FetchGamesEvent()),
      child: Scaffold(
        extendBody: true,
        backgroundColor: ColorPalette.background,
        body: Stack(
          children: [
            ColorPalette.buildLuxGlow(
              Alignment.topRight,
              ColorPalette.primaryGlow,
            ),
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [_buildSliverHeader(context), _buildSliverContent()],
            ),
          ],
        ),
        bottomNavigationBar: FadeInUp(child: _buildBottomNav(context)),
      ),
    );
  }

  Widget _buildSliverHeader(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return SliverAppBar(
      expandedHeight: 120,
      collapsedHeight: 80,
      pinned: true,
      elevation: 0,
      centerTitle: false,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        title: FadeIn(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "CONCEPS HUB",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: ColorPalette.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    "WELCOME, ${user?.displayName?.toUpperCase() ?? 'ELITE GAMER'}",
                    style: const TextStyle(
                      color: ColorPalette.textTertiary,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _buildBatteryInfo(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSliverContent() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 120),
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading) return _buildLoadingState();
            if (state is HomeLoaded) return _buildMainContent(state);
            if (state is HomeError) return _buildErrorState(state);
            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildMainContent(HomeLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeInLeft(child: _buildSectionHeader("OPERATIVE FEED")),
        const SizedBox(height: 20),
        _buildFavoritesSection(),
        const SizedBox(height: 40),
        FadeInLeft(child: _buildSectionHeader("GLOBAL DISCOVERY")),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemCount: state.games.length,
            itemBuilder: (context, index) => FadeInUp(
              delay: Duration(milliseconds: index * 40),
              duration: const Duration(milliseconds: 500),
              child: GameCard(game: state.games[index]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: ColorPalette.textPrimary,
              fontSize: 12,
            ),
          ),
          const Spacer(),
          const Text(
            "VIEW ALL",
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: ColorPalette.primary,
              letterSpacing: 1,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesSection() {
    final user = FirebaseAuth.instance.currentUser;
    return SizedBox(
      height: 220,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService().getFavorites(user?.uid ?? ''),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyFavorites();
          }

          final games = snapshot.data!.docs
              .map((doc) => GameModel.fromFirestore(doc))
              .toList();

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: games.length,
            itemBuilder: (context, index) => FadeInRight(
              delay: Duration(milliseconds: index * 40),
              child: Container(
                width: 160,
                margin: const EdgeInsets.only(right: 20),
                child: GameCard(game: games[index]),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyFavorites() {
    return Center(
      child: FadeIn(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          width: double.infinity,
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(color: ColorPalette.black(0.03), blurRadius: 20),
            ],
          ),
          child: Column(
            children: [
              Icon(
                Icons.bookmark_border_rounded,
                color: ColorPalette.textTertiary.withValues(alpha: 0.3),
                size: 40,
              ),
              const SizedBox(height: 16),
              const Text(
                "NO SAVED DATA",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: ColorPalette.textTertiary,
                  letterSpacing: 2,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBatteryInfo(BuildContext context) {
    final batteryColor = _getBatteryColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ColorPalette.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getBatteryIcon(), size: 14, color: batteryColor),
          const SizedBox(width: 6),
          Text(
            _batteryLevel,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: ColorPalette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 30),
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: ColorPalette.black(0.08),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.grid_view_rounded, "HUB"),
          _buildNavItem(1, Icons.notifications_none_rounded, "INTEL"),
          _buildNavItem(2, Icons.person_outline_rounded, "PROFILE"),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _selectedIndex = index);
        if (index == 1) context.pushNamed(RouteNames.notifications);
        if (index == 2) context.pushNamed(RouteNames.profile);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorPalette.primary.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? ColorPalette.primary
                  : ColorPalette.textTertiary,
              size: 22,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: ColorPalette.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LoadingSkeleton(height: 20, width: 200),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              itemBuilder: (_, __) => Container(
                width: 160,
                margin: const EdgeInsets.only(right: 20),
                child: const GameCardSkeleton(),
              ),
            ),
          ),
          const SizedBox(height: 40),
          const LoadingSkeleton(height: 20, width: 200),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
            ),
            itemCount: 4,
            itemBuilder: (_, __) => const GameCardSkeleton(),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(HomeError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 64,
            color: ColorPalette.error,
          ),
          const SizedBox(height: 16),
          Text(
            state.message.toUpperCase(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () =>
                context.read<HomeBloc>().add(const FetchGamesEvent()),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorPalette.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("RETRY MISSION"),
          ),
        ],
      ),
    );
  }
}
