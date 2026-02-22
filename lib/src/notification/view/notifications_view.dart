import 'package:conceps/src/apps/color_palette.dart';
import 'package:conceps/src/common/model/notification_model.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:animate_do/animate_do.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<NotificationModel> notifications = [
      NotificationModel(
        id: '1',
        title: 'New Game Available!',
        body:
            'Cyberpunk 2077 is now streaming. Experience Night City like never before.',
        timestamp: DateTime.now(),
        type: 'game',
        isRead: false,
      ),
      NotificationModel(
        id: '2',
        title: 'System Update',
        body:
            'We have improved the streaming latency by 20%. Enjoy smoother gameplay!',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        type: 'system',
        isRead: false,
      ),
      NotificationModel(
        id: '3',
        title: 'Payment Successful',
        body:
            'Your monthly subscription has been renewed. Thank you for staying with us.',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        type: 'system',
        isRead: true,
      ),
    ];

    return Scaffold(
      backgroundColor: ColorPalette.background,
      body: Stack(
        children: [
          ColorPalette.buildLuxGlow(
            Alignment.topLeft,
            ColorPalette.primaryGlow,
          ),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverAppBar(context),
              if (notifications.isEmpty)
                SliverFillRemaining(child: _buildEmptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.all(24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => FadeInUp(
                        delay: Duration(milliseconds: index * 80),
                        child: _buildNotificationItem(notifications[index]),
                      ),
                      childCount: notifications.length,
                    ),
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
        'INTELLIGENCE',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 13,
          letterSpacing: 3,
          color: ColorPalette.textPrimary,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {},
          child: const Text(
            'MARK ALL',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 11,
              color: ColorPalette.primary,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildNotificationItem(NotificationModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: ColorPalette.black(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (!item.isRead)
            Positioned(
              left: 0,
              top: 24,
              bottom: 24,
              child: Container(
                width: 4,
                decoration: const BoxDecoration(
                  color: ColorPalette.primary,
                  borderRadius: BorderRadius.horizontal(
                    right: Radius.circular(2),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIconContainer(item.type),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 15,
                                color: ColorPalette.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            _formatTimestamp(item.timestamp),
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 9,
                              color: ColorPalette.textTertiary,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.body,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          color: ColorPalette.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconContainer(String? type) {
    IconData iconData = Icons.notifications_active_rounded;
    Color color = ColorPalette.primary;
    if (type == 'game') {
      iconData = Icons.sports_esports_rounded;
      color = ColorPalette.accent;
    } else if (type == 'system') {
      iconData = Icons.bolt_rounded;
      color = ColorPalette.secondary;
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(iconData, color: color, size: 20),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: ColorPalette.black(0.05), blurRadius: 40),
              ],
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 64,
              color: ColorPalette.textTertiary.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'INTEL FEED EMPTY',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 13,
              letterSpacing: 3,
              color: ColorPalette.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'No active missions or alerts at this time.',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: ColorPalette.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final difference = DateTime.now().difference(timestamp);
    if (difference.inMinutes < 60) return '${difference.inMinutes}M';
    if (difference.inHours < 24) return '${difference.inHours}H';
    return DateFormat('MMM dd').format(timestamp).toUpperCase();
  }
}
