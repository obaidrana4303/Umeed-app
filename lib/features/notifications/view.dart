import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import '../startup/logic.dart';
import 'logic.dart';

class NotificationsPage extends StatelessWidget {
  NotificationsPage({Key? key}) : super(key: key);

  final NotificationsLogic logic = Get.put(NotificationsLogic());

  @override
  Widget build(BuildContext context) {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    return Obx(() {
      return Scaffold(
        backgroundColor: controller.isSwitched.value
            ? darkColors.bg
            : lightColors.bg,
        appBar: AppBar(
          backgroundColor: controller.isSwitched.value
              ? darkColors.panel
              : lightColors.panel,
          centerTitle: true,
          title: Text(
            'Notifications',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: controller.isSwitched.value
                  ? darkColors.text
                  : lightColors.text,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: controller.isSwitched.value ? darkColors.text : lightColors.text,
            ),
            onPressed: () => Get.back(),
          ),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: logic.notifications.length,
          itemBuilder: (context, index) {
            final notification = logic.notifications[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: controller.isSwitched.value
                    ? (notification['isUnread'] ? darkColors.accent2.withValues(alpha: 0.1) : darkColors.panel)
                    : (notification['isUnread'] ? lightColors.accent2.withValues(alpha: 0.1) : lightColors.panel),
                border: notification['isUnread'] 
                    ? Border.all(
                        color: controller.isSwitched.value ? darkColors.accent2 : lightColors.accent2,
                        width: 1
                      ) 
                    : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: notification['isUnread']
                          ? (controller.isSwitched.value ? darkColors.accent : lightColors.accent)
                          : Colors.transparent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification['title'],
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: controller.isSwitched.value
                                ? darkColors.text
                                : lightColors.text,
                            fontFamily: GoogleFonts.inter().fontFamily,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notification['message'],
                          style: TextStyle(
                            fontSize: 14,
                            color: controller.isSwitched.value
                                ? darkColors.muted
                                : lightColors.muted,
                            height: 1.4,
                            fontFamily: GoogleFonts.inter().fontFamily,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          notification['time'],
                          style: TextStyle(
                            fontSize: 12,
                            color: controller.isSwitched.value
                                ? darkColors.accent2
                                : lightColors.accent2,
                            fontFamily: GoogleFonts.inter().fontFamily,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }
}

