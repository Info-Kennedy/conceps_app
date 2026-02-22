import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/apps/route_name.dart';
import 'package:conceps/src/auth/repo/auth_repo.dart';
import 'package:conceps/src/common/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:conceps/src/profile/view/profile_skeleton.dart';
import 'package:go_router/go_router.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('ACCESS DENIED')));
    }

    return Scaffold(
      backgroundColor: ColorPalette.background,
      body: Stack(
        children: [
          ColorPalette.buildLuxGlow(
            Alignment.topLeft,
            ColorPalette.primaryGlow,
          ),
          ColorPalette.buildLuxGlow(
            Alignment.bottomRight,
            ColorPalette.secondaryGlow,
          ),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(context),
              SliverToBoxAdapter(
                child: StreamBuilder<DocumentSnapshot>(
                  stream: FirestoreService().getUserProfile(user.uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const ProfileSkeleton();
                    }
                    final data =
                        snapshot.data?.data() as Map<String, dynamic>? ?? {};
                    final name = data['name'] ?? 'Elite Gamer';
                    final phone =
                        data['phone'] ?? user.phoneNumber ?? 'REDACTED';

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: Column(
                        children: [
                          _buildAvatarSection(name, phone),
                          const SizedBox(height: 48),
                          _buildSectionHeader('OPERATIVE DETAILS'),
                          const SizedBox(height: 16),
                          _buildInfoCard([
                            _buildProfileRow(
                              'NAME',
                              name,
                              Icons.person_outline_rounded,
                            ),
                            _buildDivider(),
                            _buildProfileRow(
                              'ID',
                              user.uid.substring(0, 12).toUpperCase(),
                              Icons.fingerprint_rounded,
                            ),
                            _buildDivider(),
                            _buildProfileRow(
                              'COMMS',
                              phone,
                              Icons.phone_android_rounded,
                            ),
                          ]),
                          const SizedBox(height: 40),
                          _buildSectionHeader('COMMUNICATION CHANNELS'),
                          const SizedBox(height: 16),
                          _buildInfoCard([
                            _buildToggleRow(
                              'MISSION UPDATES',
                              'Game releases & patches',
                              'game_updates',
                            ),
                            _buildDivider(),
                            _buildToggleRow(
                              'INTEL FEED',
                              'Global news & offers',
                              'news',
                            ),
                          ]),
                          const SizedBox(height: 60),
                          _buildLogOutButton(context),
                          const SizedBox(height: 48),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: ColorPalette.textPrimary,
          size: 20,
        ),
        onPressed: () => context.pop(),
      ),
      title: const Text(
        'PROFILE HUB',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 14,
          letterSpacing: 4,
          color: ColorPalette.textPrimary,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildAvatarSection(String name, String phone) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: ColorPalette.accentGradient,
                boxShadow: [
                  BoxShadow(
                    color: ColorPalette.primary.withValues(alpha: 0.3),
                    blurRadius: 40,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: 65,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 60,
                backgroundColor: ColorPalette.background,
                child: const Icon(
                  Icons.person_rounded,
                  size: 60,
                  color: ColorPalette.primary,
                ),
              ),
            ),
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: ColorPalette.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          name.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 24,
            letterSpacing: -0.5,
            color: ColorPalette.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          phone,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            letterSpacing: 2,
            color: ColorPalette.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 11,
          letterSpacing: 2,
          color: ColorPalette.textTertiary,
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: ColorPalette.black(0.04),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  Widget _buildProfileRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Icon(icon, color: ColorPalette.primary, size: 22),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 9,
                  letterSpacing: 1.5,
                  color: ColorPalette.textTertiary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: ColorPalette.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow(String title, String subtitle, String topic) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: ColorPalette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: ColorPalette.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: true,
            activeColor: ColorPalette.primary,
            activeTrackColor: ColorPalette.primary.withValues(alpha: 0.2),
            onChanged: (v) {},
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, indent: 68, color: ColorPalette.black(0.05));
  }

  Widget _buildLogOutButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorPalette.error.withValues(alpha: 0.15)),
        boxShadow: [BoxShadow(color: ColorPalette.black(0.04), blurRadius: 20)],
      ),
      child: TextButton.icon(
        onPressed: () async {
          await AuthRepo().signOut();
          if (context.mounted) context.goNamed(RouteNames.login);
        },
        icon: const Icon(
          Icons.logout_rounded,
          color: ColorPalette.error,
          size: 20,
        ),
        label: const Text(
          'LOGOUT',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: ColorPalette.error,
            letterSpacing: 2,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
