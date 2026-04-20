import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';
import '../startup/logic.dart';
import 'logic.dart';

class CommunityPage extends StatelessWidget {
  CommunityPage({Key? key}) : super(key: key);

  final CommunityLogic logic = Get.put(CommunityLogic());
  final StartupLogic controller = Get.find<StartupLogic>();
  final DarkAppColors darkColors = DarkAppColors();
  final LightAppColors lightColors = LightAppColors();
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Obx(() {
      return Scaffold(
        backgroundColor:
            controller.isSwitched.value ? darkColors.bg : lightColors.bg,
        appBar: AppBar(
          backgroundColor:
              controller.isSwitched.value ? darkColors.bg : lightColors.bg,
          centerTitle: true,
          leading: IconButton(
              onPressed: () {
                Get.back();
              },
              icon: const Icon(Icons.arrow_back)),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Community",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: controller.isSwitched.value
                      ? darkColors.text
                      : lightColors.text,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
              Text(
                'Care together',
                style: TextStyle(
                  fontSize: 16,
                  color: controller.isSwitched.value
                      ? darkColors.accent
                      : lightColors.accent,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
            ],
          ),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 16),
          itemCount: logic.posts.length,
          itemBuilder: (context, index) {
            final post = logic.posts[index];
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  height: screenHeight * .25,
                  width: screenWidth * .90,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: controller.isSwitched.value
                        ? darkColors.gradient
                        : lightColors.gradient,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          Text(
                            post['title'],
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18,
                              color: controller.isSwitched.value
                                  ? darkColors.accent
                                  : lightColors.accent,
                              fontFamily: GoogleFonts.inter().fontFamily,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            post['subtitle'],
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              color: controller.isSwitched.value
                                  ? darkColors.muted
                                  : lightColors.muted,
                              fontFamily: GoogleFonts.inter().fontFamily,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () {
                          SnackbarUtils.showInfo('Community',
                              'You clicked: ${post['actionText']}');
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(150, 60),
                          backgroundColor: controller.isSwitched.value
                              ? darkColors.accent2
                              : lightColors.accent2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          post['actionText'],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontFamily: GoogleFonts.inter().fontFamily,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }
}
