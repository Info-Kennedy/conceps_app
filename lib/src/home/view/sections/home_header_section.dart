import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/common/services/firestore_service.dart';
import 'package:conceps/src/common/widgets/wallet_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomeHeaderSection extends StatelessWidget {
  const HomeHeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return SliverAppBar(
      expandedHeight: 72,
      collapsedHeight: 72,
      pinned: true,
      elevation: 0,
      centerTitle: false,
      backgroundColor: ColorPalette.background,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.zero,
        title: SizedBox(
          height: 72,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: ColorPalette.textPrimary,
                      size: 24,
                    ),
                    style: IconButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(40, 40),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StreamBuilder<DocumentSnapshot>(
                      stream: user != null
                          ? FirestoreService().getUserProfile(user.uid)
                          : null,
                      builder: (context, snapshot) {
                        final data = snapshot.data?.data() as Map<String, dynamic>?;
                        final name = data?['name'] as String?;
                        final fullName = name ?? user?.displayName ?? 'Gamer';
                        final parts = fullName.split(' ');
                        final line1 = parts.isNotEmpty ? parts.first : fullName;
                        final line2 = parts.length > 1 ? parts.sublist(1).join(' ') : '';
                        return Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: ColorPalette.surface,
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: ColorPalette.surfaceDark,
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: ColorPalette.primary,
                                  size: 24,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (line2.isEmpty)
                                    Text(
                                      line1,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                        color: ColorPalette.textPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    )
                                  else ...[
                                    Text(
                                      line1,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        color: ColorPalette.textPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      line2,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: ColorPalette.textSecondary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  const WalletButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
