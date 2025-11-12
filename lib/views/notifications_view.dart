import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// Import widgets
import '../widgets/custom_card.dart';

// Import theme
import '../theme/app_theme.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildNotificationsList(NotificationType.all),
                _buildNotificationsList(NotificationType.predictions),
                _buildNotificationsList(NotificationType.promotions),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifications',
                      style: AppTheme.titleLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Stay updated with your astrology journey',
                      style: AppTheme.bodyMedium.copyWith(
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                FontAwesomeIcons.slidersH,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppTheme.surfaceColor,
      child: TabBar(
        controller: _tabController,
        indicatorColor: AppTheme.primaryColor,
        labelColor: AppTheme.primaryColor,
        unselectedLabelColor: AppTheme.textSecondary,
        tabs: const [
          Tab(text: 'All'),
          Tab(text: 'Predictions'),
          Tab(text: 'Promotions'),
        ],
      ),
    );
  }

  Widget _buildNotificationsList(NotificationType type) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (type == NotificationType.all ||
            type == NotificationType.predictions) ...[
          _buildNotificationCard(
            icon: FontAwesomeIcons.star,
            iconColor: AppTheme.primaryColor,
            title: 'Daily Horoscope Ready',
            message:
                'Your Leo horoscope for today has been generated. Check your lucky numbers and predictions.',
            time: '2 hours ago',
            isUnread: true,
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            icon: FontAwesomeIcons.heart,
            iconColor: AppTheme.pinkColor,
            title: 'Marriage Compatibility Report',
            message:
                'Your marriage compatibility analysis with Priya is ready. Excellent match found!',
            time: '1 day ago',
            isUnread: false,
          ),
        ],
        if (type == NotificationType.all ||
            type == NotificationType.promotions) ...[
          const SizedBox(height: 12),
          _buildNotificationCard(
            icon: FontAwesomeIcons.gift,
            iconColor: AppTheme.purpleColor,
            title: 'Special Offer: 50% Off',
            message:
                'Get 50% discount on detailed birth chart analysis. Limited time offer!',
            time: '2 days ago',
            isUnread: true,
          ),
          const SizedBox(height: 12),
          _buildNotificationCard(
            icon: FontAwesomeIcons.calendarCheck,
            iconColor: AppTheme.successColor,
            title: 'Consultation Reminder',
            message:
                'Your appointment with Dr. Sharma is scheduled for tomorrow at 3:00 PM.',
            time: '3 days ago',
            isUnread: false,
          ),
        ],
      ],
    );
  }

  Widget _buildNotificationCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required String time,
    required bool isUnread,
  }) {
    return CustomCard(
      padding: const EdgeInsets.all(16),
      backgroundColor:
          isUnread ? AppTheme.primaryColor.withOpacity(0.05) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: AppTheme.titleSmall.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  time,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum NotificationType { all, predictions, promotions }
