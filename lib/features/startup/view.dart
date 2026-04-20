import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
// import 'package:umeed_app/features/bottom_navigation.dart';
import 'package:umeed_app/features/auth/login/view.dart';
import 'logic.dart';
import 'package:umeed_app/core/widgets/glass_primary_button.dart';
import 'dart:ui'; // Import for ImageFilter

class StartupPage extends StatelessWidget {
  StartupPage({Key? key}) : super(key: key);

  final StartupLogic controller = Get.find<StartupLogic>();
  final DarkAppColors darkColors = DarkAppColors();
  final LightAppColors lightColors = LightAppColors();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = controller.isSwitched.value;
      final BaseAppColors colors = isDark ? darkColors : lightColors;

      return Scaffold(
        backgroundColor: colors.bg,
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark ? colors.gradient : null,
            color: isDark ? null : colors.bg,
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(colors),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroSection(context, colors, isDark),
                        const SizedBox(height: 40),
                        _buildMissionSection(context, colors, isDark),
                        const SizedBox(height: 100), // Space for bottom button
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: SizedBox(
            width: double.infinity,
            height: 64,
            child: GlassPrimaryButton(
              text: "Get Started",
              colors: colors,
              enableSlide: false,
              onTap: () {
                Get.to(() => LoginPage());
              },
            ),
          ),
        ),
      );
    });
  }

  Widget _buildHeader(BaseAppColors colors) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 24.0,
            vertical: 12.0,
          ), // Reduced vertical padding
          decoration: BoxDecoration(
            color: colors.bg.withValues(
              alpha: 0.7,
            ), // Semi-transparent background
            border: Border(
              bottom: BorderSide(
                color: colors.muted.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Logo & Brand
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: colors.accent.withValues(alpha: 0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/logo.png',
                      height: 36, // Slightly larger logo
                      width: 36,
                      fit: BoxFit.contain,
                      color: colors.text, // Adapt logo color to theme
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "UMEED",
                    style: GoogleFonts.righteous(
                      // Elegant serif for nature vibe
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colors.text,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),

              // Theme Switcher
              Container(
                height: 36,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.panel.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.muted.withValues(alpha: 0.1),
                  ),
                ),
                child: Switch(
                  value: controller.isSwitched.value,
                  onChanged: (value) => controller.isSwitched.value = value,
                  activeThumbColor: colors.accent,
                  activeTrackColor: colors.bg,
                  inactiveThumbColor: colors.muted,
                  inactiveTrackColor: colors.bg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(
    BuildContext context,
    BaseAppColors colors,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      width: double.infinity,
      height: 450, // Slightly taller for better aspect ratio
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: isDark ? 0.3 : 0.1,
            ), // Reduced opacity
            blurRadius: 20, // Reduced blur
            offset: const Offset(0, 10),
          ),
        ],
        image: const DecorationImage(
          image: CachedNetworkImageProvider(
            'https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?q=80&w=800&auto=format&fit=crop',
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withValues(alpha: 0.2),
              Colors.black.withValues(alpha: 0.8),
            ],
            stops: const [0.0, 0.6, 1.0],
          ),
        ),
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ClipRRect(
              // Clip the blur
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 10,
                  sigmaY: 10,
                ), // Stronger, smoother blur
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    "Plant a Tree",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Grow a\nGreener Future",
              style: GoogleFonts.outfit(
                fontSize: 48, // Larger font
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1.0,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Join millions in the global effort to restore our planet's lungs.",
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.white.withValues(alpha: 0.95), // Higher contrast
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionSection(
    BuildContext context,
    BaseAppColors colors,
    bool isDark,
  ) {
    final List<Map<String, dynamic>> missionData = [
      {
        "id": "01",
        "title": "Health Impact",
        "subtitle": "Breathe cleaner air",
        "description":
            "Our forests act as giant air filters, removing pollutants and providing fresh oxygen for millions.",
        "image":
            "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?q=80&w=600&auto=format&fit=crop",
        "icon": Icons.air,
      },
      {
        "id": "02",
        "title": "Natural Shade",
        "subtitle": "Cool the planet",
        "description":
            "Urban canopies reduce city temperatures by up to 8°C, combating the urban heat island effect.",
        "image":
            "https://images.unsplash.com/photo-1518173946687-a4c8892bbd9f?q=80&w=600&auto=format&fit=crop",
        "icon": Icons.water_drop,
      },
      {
        "id": "03",
        "title": "Biodiversity",
        "subtitle": "Protect wildlife",
        "description":
            "Restoring habitats ensures that thousands of species have a safe place to thrive and grow.",
        "image":
            "https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?q=80&w=600&auto=format&fit=crop", // Updated image
        "icon": Icons.grass,
      },
      {
        "id": "04",
        "title": "Future Growth",
        "subtitle": "Sustain tomorrow",
        "description":
            "Planting specifically for longevity ensures resources for the next generation.",
        "image":
            "https://images.unsplash.com/photo-1502082553048-f009c37129b9?q=80&w=600&auto=format&fit=crop",
        "icon": Icons.wb_sunny,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "MAKE A CHANGE",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.accent,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Our Mission",
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: colors.text,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Text(
                      "Explore",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors.muted,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward, size: 16, color: colors.muted),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Carousel Section
        SizedBox(
          height: 420,
          child: PageView.builder(
            controller: PageController(viewportFraction: 0.85),
            onPageChanged: (index) => controller.activePageIndex.value = index,
            itemCount: missionData.length,
            itemBuilder: (context, index) {
              final item = missionData[index];
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Obx(
                  () => MissionCard(
                    id: item["id"],
                    title: item["title"],
                    subtitle: item["subtitle"],
                    description: item["description"],
                    imageUrl: item["image"],
                    icon: item["icon"],
                    isActive: controller.activePageIndex.value == index,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // Pagination Indicator
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: List.generate(missionData.length, (index) {
                  return Obx(() {
                    final isActive = controller.activePageIndex.value == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 8),
                      height: 6,
                      width: isActive ? 32 : 8,
                      decoration: BoxDecoration(
                        color: isActive
                            ? colors.accent
                            : colors.muted.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  });
                }),
              ),
              Obx(
                () => Text(
                  "${(controller.activePageIndex.value + 1).toString().padLeft(2, '0')} — ${missionData.length.toString().padLeft(2, '0')}",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MissionCard extends StatelessWidget {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;
  final IconData icon;
  final bool isActive;

  const MissionCard({
    Key? key,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imageUrl,
    required this.icon,
    required this.isActive,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, isActive ? -8 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isActive ? 0.2 : 0.1),
            blurRadius: isActive ? 25 : 15,
            offset: Offset(0, isActive ? 15 : 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            // Background Image with Zoom
            AnimatedScale(
              scale: isActive ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeInOut,
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.2),
                    Colors.black.withValues(alpha: 0.9),
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Glassmorphism Badge
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, color: Colors.white, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              "Goal $id",
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Text Content
                  AnimatedSlide(
                    offset:
                        isActive ? const Offset(0, 0) : const Offset(0, 0.1),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: const Color(
                              0xFFA7F3D0,
                            ), // Emerald 200 equivalent
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        // Accordion Text Reveal
                        AnimatedSize(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            height: isActive ? null : 0,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 12.0),
                              child: AnimatedOpacity(
                                opacity: isActive ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 500),
                                child: Text(
                                  description,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Colors.white.withValues(alpha: 0.9),
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ),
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
      ),
    );
  }
}
