import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/utils/cache_manager.dart';
import 'package:umeed_app/core/widgets/custom_app_bar.dart';
import 'package:umeed_app/core/widgets/metric_card.dart';
import 'package:umeed_app/core/widgets/progress_bar.dart';
import 'package:umeed_app/data/services/dashboard_sync_service.dart';
import 'package:umeed_app/features/startup/logic.dart';
import 'widgets/goal_bottom_sheet.dart';

class ImpactPage extends StatelessWidget {
  const ImpactPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();
    final userId = UserController.to.user?.uid;

    return Obx(() {
      final currentColors = controller.isSwitched.value ? darkColors : lightColors;

      return Scaffold(
        backgroundColor: currentColors.bg,
        appBar: const CustomAppBar(
          title: 'Impact',
          subtitle: 'Your contribution',
          showBackButton: true,
        ),
        body: RefreshIndicator(
          color: currentColors.accent,
          backgroundColor: currentColors.panel,
          onRefresh: () async {
            if (userId != null) {
              await DashboardSyncService.instance.forceSync(userId);
            }
          },
          child: ValueListenableBuilder<AnalyticsState>(
            valueListenable: DashboardSyncService.instance.analyticsState,
            builder: (context, state, _) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Metrics Grid
                    Row(
                      children: [
                        Expanded(
                          child: MetricCard(
                            value: '${state.totalCo2.toStringAsFixed(1)}kg',
                            label: 'CO₂ Saved /yr',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: MetricCard(
                            value: '${state.totalTrees}',
                            label: 'Trees',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // AI Insight Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: currentColors.panel.withValues(alpha: 0.5),
                        border: Border.all(
                          color: currentColors.accent.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.auto_awesome, 
                                size: 16, 
                                color: currentColors.accent
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'AI INSIGHT',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                  color: currentColors.accent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.summaryInsight.isEmpty ? 'Analyzing your impact...' : state.summaryInsight,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: currentColors.text,
                              fontFamily: GoogleFonts.inter().fontFamily,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (state.bestSpecies.isNotEmpty)
                            Text(
                              'Best Species: ${state.bestSpecies}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: currentColors.accent2,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Monthly Goal Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: currentColors.gradient,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Monthly Goal',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: currentColors.text,
                                  fontFamily: GoogleFonts.inter().fontFamily,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Get.bottomSheet(GoalBottomSheet(currentGoal: state.monthlyGoal)),
                                child: Icon(Icons.edit_note_rounded, color: currentColors.text),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (state.monthlyGoal <= 0)
                            Center(
                              child: TextButton.icon(
                                onPressed: () => Get.bottomSheet(GoalBottomSheet(currentGoal: state.monthlyGoal)),
                                icon: const Icon(Icons.add_circle_outline),
                                label: const Text('Tap to set your monthly goal 🎯'),
                                style: TextButton.styleFrom(
                                  foregroundColor: currentColors.accent,
                                ),
                              ),
                            )
                          else ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Target: ${state.monthlyGoal.toInt()}kg CO₂',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: currentColors.muted,
                                    fontFamily: GoogleFonts.inter().fontFamily,
                                  ),
                                ),
                                Text(
                                  '${(state.currentProgress * 100).toInt()}%',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _getGoalColor(state.currentProgress),
                                    fontFamily: GoogleFonts.inter().fontFamily,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            CustomProgressBar(
                              progress: state.currentProgress,
                              color: _getGoalColor(state.currentProgress),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Goal status: ${((1 - state.currentProgress) * state.monthlyGoal).toInt()}kg remaining',
                              style: TextStyle(
                                fontSize: 12,
                                color: currentColors.accent2,
                                fontFamily: GoogleFonts.inter().fontFamily,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Leaderboard Card (STATIC - DO NOT MODIFY PER USER RULES)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: currentColors.gradient,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Community Leaderboard',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: currentColors.text,
                              fontFamily: GoogleFonts.inter().fontFamily,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildLeaderboardItem('1. Green Warriors', '1,247 trees', false, currentColors),
                          _buildLeaderboardItem('2. EcoFriends', '891 trees', false, currentColors),
                          _buildLeaderboardItem('3. You', '${state.totalTrees} trees', true, currentColors),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Recent Activity Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: currentColors.gradient,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recent Activity',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: currentColors.text,
                              fontFamily: GoogleFonts.inter().fontFamily,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (userId != null)
                            StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(userId)
                                  .collection('activities')
                                  .orderBy('timestamp', descending: true)
                                  .limit(10)
                                  .snapshots(),
                              builder: (context, snapshot) {
                                List<Map<String, dynamic>> activities = [];
                                
                                if (snapshot.hasData) {
                                  activities = snapshot.data!.docs
                                      .map((doc) => doc.data() as Map<String, dynamic>)
                                      .toList();
                                  CacheManager.cacheActivities(activities);
                                } else {
                                  // During loading or offline, try to show from cache
                                  return FutureBuilder<Map<String, dynamic>>(
                                    future: CacheManager.getAllCachedData(),
                                    builder: (context, cacheSnapshot) {
                                      final cachedList = cacheSnapshot.data?['activities'] as List<dynamic>? ?? [];
                                      if (cachedList.isEmpty) return const SizedBox.shrink();
                                      return _buildActivityList(cachedList.cast<Map<String, dynamic>>(), currentColors);
                                    },
                                  );
                                }

                                if (activities.isEmpty) {
                                  return Text(
                                    'No recent activity found.',
                                    style: TextStyle(fontSize: 12, color: currentColors.muted),
                                  );
                                }

                                return _buildActivityList(activities, currentColors);
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    });
  }

  Widget _buildActivityList(List<Map<String, dynamic>> activities, BaseAppColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: activities.map((activity) {
        final type = activity['activityType'] as String;
        final rawTimestamp = activity['timestamp'];
        DateTime timestamp;
        if (rawTimestamp is Timestamp) {
          timestamp = rawTimestamp.toDate();
        } else if (rawTimestamp is String) {
          timestamp = DateTime.parse(rawTimestamp);
        } else {
          timestamp = DateTime.now();
        }
        
        final timeStr = timeago.format(timestamp);
        
        String actionText = '';
        switch (type) {
          case 'tree_planted':
            actionText = '🌱 You planted a ${activity['metadata']?['species'] ?? 'tree'}';
            break;
          case 'map_viewed':
            actionText = '🗺️ You viewed Smart Map';
            break;
          case 'analysis_done':
            actionText = '📊 Area analysis completed';
            break;
          case 'leaderboard_viewed':
            actionText = '🏆 You checked the leaderboard';
            break;
          case 'user_login':
            actionText = '👋 You logged into your account';
            break;
          default:
            actionText = '• Action completed';
        }
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            '$actionText • $timeStr',
            style: TextStyle(
              fontSize: 12,
              color: colors.muted,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLeaderboardItem(String name, String trees, bool isUser, BaseAppColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colors.accent2.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: TextStyle(
              fontSize: 13,
              color: colors.muted,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          Text(
            trees,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isUser ? colors.accent : colors.text,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
        ],
      ),
    );
  }

  Color _getGoalColor(double progress) {
    if (progress >= 0.75) return Colors.green;
    if (progress >= 0.40) return Colors.orange;
    return Colors.red;
  }
}
