import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:umeed_app/core/controllers/theme_controller.dart';
import 'package:umeed_app/data/models/tree_cover_model.dart';
import 'package:umeed_app/data/models/groq_recommendation.dart';
import 'package:umeed_app/data/services/tree_cover_service.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'logic.dart';
import 'widgets/planting_panel.dart';

class SmartMapPage extends StatefulWidget {
  const SmartMapPage({Key? key}) : super(key: key);

  @override
  State<SmartMapPage> createState() => _SmartMapPageState();
}

class _SmartMapPageState extends State<SmartMapPage>
    with TickerProviderStateMixin {
  final SmartMapLogic logic = Get.put(SmartMapLogic());
  final ThemeController themeController = Get.find<ThemeController>();

  bool _sidebarOpen = false;
  late final AnimationController _sidebarAnim;
  late final Animation<double> _slideAnim;
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  late final AnimationController _plantingSheetController;
  late final Animation<double> _plantingScaleAnim;
  late final Animation<double> _plantingBlurAnim;

  double get _sidebarWidth {
    final width = MediaQuery.of(context).size.width;
    if (width > 900) return 400.0; // Large tablets
    if (width > 600) return 360.0; // Smaller tablets
    return (width * 0.85).clamp(280.0, 320.0); // Mobile
  }

  @override
  void initState() {
    super.initState();
    _sidebarAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnim = CurvedAnimation(
      parent: _sidebarAnim,
      curve: Curves.easeInOutCubic,
    );

    _plantingSheetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _plantingScaleAnim = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _plantingSheetController,
        curve: const Cubic(0.22, 1, 0.36, 1),
      ),
    );

    _plantingBlurAnim = Tween<double>(begin: 0.0, end: 4.0).animate(
      CurvedAnimation(
        parent: _plantingSheetController,
        curve: const Cubic(0.22, 1, 0.36, 1),
      ),
    );
  }

  @override
  void dispose() {
    _sidebarAnim.dispose();
    _sheetController.dispose();
    _plantingSheetController.dispose();
    super.dispose();
  }

  void _toggleSidebar() {
    setState(() => _sidebarOpen = !_sidebarOpen);
    if (_sidebarOpen) {
      _sidebarAnim.forward();
    } else {
      _sidebarAnim.reverse();
    }
  }

  void _closeSidebar() {
    if (_sidebarOpen) {
      setState(() => _sidebarOpen = false);
      _sidebarAnim.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── 1. Full-Screen Map (with Scale & Blur) ──────────────────────────
          Obx(() => AnimatedBuilder(
            animation: _plantingSheetController,
            builder: (context, child) {
              return ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: _plantingBlurAnim.value,
                  sigmaY: _plantingBlurAnim.value,
                ),
                child: Transform.scale(
                  scale: _plantingScaleAnim.value,
                  child: child,
                ),
              );
            },
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: logic.currentLocation.value,
                    zoom: 14,
                  ),
                  onMapCreated: logic.onMapCreated,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  markers: logic.markers.toSet(),
                  circles: logic.circles.toSet(),
                  polygons: logic.treeCoverPolygons.toSet(),
                  tileOverlays: logic.tileOverlays.toSet(),
                  mapType: logic.currentMapType.value,
                  onTap: (pos) {
                    logic.isLayerMenuOpen.value = false;
                    logic.clearTreeCoverCell();
                    logic.onMapTap(pos);
                    _closeSidebar();
                  },
                  onLongPress: (pos) {
                    HapticFeedback.heavyImpact();
                    logic.handleMapLongPress(pos);
                    _plantingSheetController.forward();
                  },
                ),
                // ── Ripple/Pulse Effect on Long Press ────────────────────────
                Obx(() {
                  final pos = logic.selectedPlantingLocation.value;
                  if (pos == null) return const SizedBox.shrink();
                  return _buildPulseEffect(pos);
                }),
              ],
            ),
          )),

          // ── 2. Top Navigation & Search ──────────────────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            right: 16,
            child: Row(
              children: [
                _buildGlassButton(
                  icon: Icons.arrow_back,
                  onTap: () => Get.back(),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: Colors.grey[400], size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: logic.searchController,
                              onChanged: logic.searchPlaces,
                              decoration: InputDecoration(
                                hintText: 'Search location...',
                                hintStyle: GoogleFonts.inter(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                suffixIcon: Obx(() => logic.searchQuery.isNotEmpty 
                                  ? IconButton(
                                      icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                                      onPressed: () {
                                        logic.clearSearch();
                                      },
                                    )
                                  : const SizedBox.shrink()
                                ),
                              ),
                              style: GoogleFonts.inter(
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ),
              ],
            ),
          ),

          // ── 2a. Search Results Overlay ──────────────────────────────────────
          Obx(() {
            if (logic.searchPredictions.isEmpty) return const SizedBox.shrink();
            
            return Positioned(
              top: MediaQuery.of(context).padding.top + 68,
              left: 16 + 52 + 12, // Align with the search bar text
              right: 16,
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.98),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
                ),
                clipBehavior: Clip.antiAlias,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: logic.searchPredictions.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      color: Colors.grey[200],
                    ),
                    itemBuilder: (context, index) {
                      final prediction = logic.searchPredictions[index];
                      final mainText = prediction['structured_formatting']?['main_text'] ?? '';
                      final secondaryText = prediction['structured_formatting']?['secondary_text'] ?? '';
                      
                      return ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.location_on, size: 18, color: Color(0xFF10b981)),
                        ),
                        title: Text(
                          mainText,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        subtitle: Text(
                          secondaryText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                        onTap: () => logic.selectPrediction(prediction),
                      );
                    },
                  ),
                ),
              ),
            );
          }),

          // ── 3. Right Controls ──────────────────────────────────────────────
          Positioned(
            top: 130,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Obx(() => Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildGlassButton(
                          icon: Icons.layers,
                          onTap: logic.toggleLayerMenu,
                          active: logic.isLayerMenuOpen.value,
                          activeColor: const Color(0xFF10b981),
                        ),
                        if (logic.isLayerMenuOpen.value) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: 220,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('BASE MAP',
                                      style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.grey[600],
                                          letterSpacing: 1.1)),
                                  const SizedBox(height: 10),
                                  _buildLayerOption('Default', MapType.normal),
                                  _buildLayerOption('Satellite', MapType.satellite),
                                  _buildLayerOption('Terrain', MapType.terrain),
                                  const Divider(height: 24, color: Colors.black12),
                                  Text('OVERLAYS',
                                      style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.grey[600],
                                          letterSpacing: 1.1)),
                                  const SizedBox(height: 10),
                                  Obx(() => _buildToggleOption(
                                        'ESA WorldCover',
                                        logic.isWorldCoverEnabled.value,
                                        (val) => logic.toggleWorldCoverLayer(val),
                                      )),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                      ],
                    )),
                const SizedBox(height: 12),
                _buildGlassButton(
                  icon: Icons.my_location,
                  onTap: () {
                    logic.mapController?.animateCamera(
                      CameraUpdate.newLatLng(logic.currentLocation.value),
                    );
                  },
                ),
                const SizedBox(height: 12),
                if (!logic.isOrganizer)
                Obx(() => _buildGlassButton(
                      icon: Icons.park,
                      onTap: logic.toggleTreeCoverMode,
                      active: logic.isTreeCoverMode.value,
                      activeColor: const Color(0xFF16a34a),
                    )),
                const SizedBox(height: 12),
                if (!logic.isOrganizer)
                _buildGlassButton(
                  icon: Icons.menu,
                  onTap: _toggleSidebar,
                  active: _sidebarOpen,
                  activeColor: const Color(0xFF047857),
                ),
              ],
            ),
          ),


          // ── 5. Draggable Bottom Sheet ───────────────────────────────────────
          if (!logic.isOrganizer)
          DraggableScrollableSheet(
            initialChildSize: 0.15,
            minChildSize: 0.15,
            maxChildSize: 0.9,
            controller: _sheetController,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          margin: const EdgeInsets.only(top: 12, bottom: 20),
                          width: 48,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Smart Map',
                                    style: GoogleFonts.outfit(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black87,
                                        letterSpacing: -0.5)),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(Icons.eco,
                                        size: 16, color: Color(0xFF10b981)),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Find your perfect planting zone',
                                        style: GoogleFonts.inter(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey[500]),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Obx(() => logic.isTreeCoverMode.value
                              ? GestureDetector(
                                  onTap: logic.shareTreeCoverResults,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF16a34a).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(Icons.share_rounded,
                                        size: 20,
                                        color: Color(0xFF16a34a)),
                                  ),
                                )
                              : Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(Icons.info_outline,
                                      size: 20, color: Colors.grey[400]),
                                )),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Tree Cover Analysis Summary
                      Obx(() {
                        final res = logic.treeCoverResult.value;
                        if (!logic.isTreeCoverMode.value ||
                            !logic.showAnalysisSummary.value ||
                            res.status != TreeCoverStatus.success ||
                            res.data == null) {
                          return const SizedBox.shrink();
                        }
                        final m = res.data!.overallMetrics;
                        final z = res.data!.zoneSummary;
                        return _buildAnalysisSummaryCard(m, z);
                      }),

                      // 2. AI Recommendation Cards (Top Tiles)
                      Obx(() {
                        final res = logic.treeCoverResult.value;
                        if (!logic.isTreeCoverMode.value ||
                            res.status != TreeCoverStatus.success ||
                            res.data == null) {
                          return const SizedBox.shrink();
                        }
                        return _buildTopRecommendationsCard(logic.topRecommendations);
                      }),

                      // AI Insights Section
                      Obx(() {
                        final res = logic.treeCoverResult.value;
                        if (!logic.isTreeCoverMode.value ||
                            res.status != TreeCoverStatus.success) {
                          return const SizedBox.shrink();
                        }
                        return _buildAIInsightsSection();
                      }),

                      // Discovery zones (removed dummy data)
                      Obx(() {
                        if (logic.isTreeCoverMode.value) {
                          return const SizedBox.shrink();
                        }
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 40),
                              Icon(Icons.map_outlined, size: 64, color: Colors.grey[200]),
                              const SizedBox(height: 16),
                              Text(
                                'Select a point or use Tree Mode\nto start analysis',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.grey[400],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              );
            },
          ),

          // ── 6. Tree Cover: Cell Popup (synced with sheet) ──────────────────
          Obx(() {
            final cell = logic.selectedCell.value;
            if (cell == null) return const SizedBox.shrink();
            return AnimatedBuilder(
              animation: _sheetController,
              builder: (context, _) {
                final screenWidth = MediaQuery.of(context).size.width;
                final screenHeight = MediaQuery.of(context).size.height;
                final sheetSize = _sheetController.isAttached
                    ? _sheetController.size
                    : 0.15;
                final bottomOffset = screenHeight * sheetSize + 12;
                final popupWidth = (screenWidth * 0.45).clamp(180.0, 240.0);
                
                return Positioned(
                  bottom: bottomOffset,
                  left: 16,
                  width: popupWidth,
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.97),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 10)
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Zone ${cell.properties.zone}',
                                  style: GoogleFonts.outfit(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87)),
                              GestureDetector(
                                onTap: logic.clearTreeCoverCell,
                                child: const Icon(Icons.close,
                                    size: 16, color: Colors.grey),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _tcRow('🌳 Trees',
                              '${cell.properties.treePercentage.toStringAsFixed(1)}%'),
                          _tcRow('🏙️ Built-up',
                              '${cell.properties.builtUpPercentage.toStringAsFixed(1)}%'),
                          _tcRow('🏷️ Class', cell.properties.predominantClass),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }),

          // ── 7. Filter Toggle (synced with sheet) ───────────────────────────
          Obx(() {
            final res = logic.treeCoverResult.value;
            if (!logic.isTreeCoverMode.value ||
                res.status != TreeCoverStatus.success ||
                res.data == null ||
                logic.topRecommendations.isEmpty) {
              return const SizedBox.shrink();
            }
            return AnimatedBuilder(
              animation: _sheetController,
              builder: (context, _) {
                final screenHeight = MediaQuery.of(context).size.height;
                final sheetSize = _sheetController.isAttached
                    ? _sheetController.size
                    : 0.15;
                final bottomOffset = screenHeight * sheetSize + 8;
                return Positioned(
                  bottom: bottomOffset,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Obx(() => GestureDetector(
                            onTap: logic.toggleRecommendationsOnly,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: logic.showOnlyRecommendations.value
                                    ? const Color(0xFF00C853)
                                    : Colors.white.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: const Color(0xFF00C853), width: 1.5),
                                boxShadow: const [
                                  BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 6,
                                      offset: Offset(0, 2))
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.eco_rounded,
                                      size: 16,
                                      color: logic.showOnlyRecommendations.value
                                          ? Colors.white
                                          : const Color(0xFF00C853)),
                                  const SizedBox(width: 6),
                                  Text('Top Spots Only',
                                      style: GoogleFonts.inter(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              logic.showOnlyRecommendations.value
                                                  ? Colors.white
                                                  : const Color(0xFF00C853))),
                                ],
                              ),
                            ),
                          )),
                    ],
                  ),
                );
              },
            );
          }),

          // ── 8. Tree Cover: Error / Loading ─────────────────────────────────
          Obx(() {
            final res = logic.treeCoverResult.value;
            if (!logic.isTreeCoverMode.value) return const SizedBox.shrink();
            if (res.status == TreeCoverStatus.loading) {
              return const Positioned(
                bottom: 250,
                left: 0,
                right: 0,
                child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF16a34a))),
              );
            }
            if (res.status == TreeCoverStatus.error) {
              return Positioned(
                bottom: 250,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(res.errorMessage ?? 'Analysis failed',
                              style: GoogleFonts.inter(
                                  fontSize: 13, color: Colors.red.shade700))),
                      IconButton(
                          icon: const Icon(Icons.refresh, color: Colors.red),
                          onPressed: () => logic.selectTreeCoverRadius(
                              logic.selectedTreeRadius.value)),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          // ── 9. Recommendation Detail Overlay ────────────────────────────────
          Obx(() {
            final rec = logic.selectedRecommendation.value;
            if (rec == null) return const SizedBox.shrink();
            return Positioned.fill(
              child: GestureDetector(
                onTap: logic.clearRecommendation,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.4),
                  alignment: Alignment.bottomCenter,
                  child: GestureDetector(
                    onTap: () {},
                    child:
                        _recommendationBottomSheet(context: context, rec: rec),
                  ),
                ),
              ),
            );
          }),

          // ── 10. Collapsible Left Sidebar ─────────────────────────────────────
          AnimatedBuilder(
            animation: _slideAnim,
            builder: (context, child) {
              final offset = (_sidebarWidth + 12) * (1 - _slideAnim.value);
              return Positioned(
                top: 0,
                bottom: 0,
                left: -offset,
                child: child!,
              );
            },
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 80, bottom: 16, left: 12),
                child: _buildSidebar(),
              ),
            ),
          ),

          // ── 11. Sidebar interaction tab ──────────────────────────────────────
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                if (details.primaryVelocity != null) {
                  if (details.primaryVelocity! > 100 && !_sidebarOpen) {
                    _toggleSidebar();
                  } else if (details.primaryVelocity! < -100 && _sidebarOpen) {
                    _toggleSidebar();
                  }
                }
              },
              behavior: HitTestBehavior.translucent,
              child: SizedBox(width: _sidebarOpen ? _sidebarWidth + 20 : 16),
            ),
          ),

          // ── 12. ESA WorldCover Legend ─────────────────────────────────────────
          Obx(() {
            if (!logic.isWorldCoverEnabled.value ||
                !logic.showWorldCoverLegend.value) {
              return const SizedBox.shrink();
            }
            return Positioned(
              top: 100,
              right: 70,
              child: _buildWorldCoverLegend(),
            );
          }),

          // ── 13. Planting Panel Overlay ───────────────────────────────────────
          _buildPlantingOverlay(),
        ],
      ),
    );
  }

  Widget _buildPlantingOverlay() {
    return Obx(() {
      if (!logic.isPlantingModeActive.value) return const SizedBox.shrink();

      return AnimatedBuilder(
        animation: _plantingSheetController,
        builder: (context, child) {
          final slide = (1.0 - _plantingSheetController.value) * 600;
          return Stack(
            children: [
              // Dark dim background
              GestureDetector(
                onTap: () {
                  _plantingSheetController.reverse();
                  logic.clearPlantingMode();
                },
                child: Container(
                  color: Colors.black.withValues(alpha: 0.25 * _plantingSheetController.value),
                ),
              ),
              Transform.translate(
                offset: Offset(0, slide),
                child: PlantingPanel(
                  onDismiss: () {
                    _plantingSheetController.reverse();
                    logic.clearPlantingMode();
                  },
                ),
              ),
            ],
          );
        },
      );
    });
  }

  Widget _buildPulseEffect(LatLng pos) {
    return FutureBuilder<ScreenCoordinate>(
      future: logic.mapController?.getScreenCoordinate(pos),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final point = snapshot.data!;
        return Positioned(
          left: point.x.toDouble() - 30,
          top: point.y.toDouble() - 30,
          child: const IgnorePointer(child: _PulseCircle()),
        );
      },
    );
  }


  // ─── Helper Widgets ────────────────────────────────────────────────────────

  Widget _buildGlassButton({
    required IconData icon,
    required VoidCallback onTap,
    bool active = false,
    Color activeColor = const Color(0xFF10b981),
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, size: 22, color: active ? Colors.white : Colors.black87),
      ),
    );
  }

  Widget _buildLayerOption(String label, MapType mapType) {
    return Obx(() {
      final isSelected = logic.currentMapType.value == mapType;
      return GestureDetector(
        onTap: () => logic.setMapType(mapType),
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF10b981).withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 16,
                color: isSelected ? const Color(0xFF10b981) : Colors.grey,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? const Color(0xFF10b981) : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildToggleOption(
      String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.inter(fontSize: 13, color: Colors.black87)),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: const Color(0xFF10b981),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }

  Widget _buildAnalysisSummaryCard(OverallMetrics m, ZoneSummary z) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFf0fdf4), Color(0xFFdcfce7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF86efac), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.analytics_outlined,
                      size: 18, color: Color(0xFF16a34a)),
                  const SizedBox(width: 6),
                  Text('Analysis Summary',
                      style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF15803d))),
                ],
              ),
              GestureDetector(
                onTap: logic.dismissAnalysisSummary,
                child: const Icon(Icons.close, size: 18, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _metricBar('🌳 Tree Cover', m.treePercentage, const Color(0xFF16a34a)),
          const SizedBox(height: 8),
          _metricBar('🏙️ Built-up', m.builtUpPercentage, const Color(0xFFef4444)),
          const SizedBox(height: 8),
          _metricBar('🌾 Cropland', m.croplandPercentage, const Color(0xFFf59e0b)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _zoneChip('✅ ${z.highlySuitableCount} Suitable', const Color(0xFF16a34a)),
              _zoneChip('🟡 ${z.moderatelySuitableCount} Moderate', const Color(0xFFf59e0b)),
              _zoneChip('❌ ${z.unsuitableCount} Unsuitable', const Color(0xFFef4444)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricBar(String label, double pct, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(label,
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.black54),
                  overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 8),
            Text('${pct.toStringAsFixed(1)}%',
                style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (pct / 100).clamp(0.0, 1.0),
            backgroundColor: Colors.black.withValues(alpha: 0.07),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _zoneChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label,
          style: GoogleFonts.inter(
              fontSize: 10, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Widget _buildAIInsightsSection() {
    return Obx(() {
      final groq = logic.groqRecommendation.value;
      final isLoading = logic.isLoadingGroq.value;

      if (isLoading) {
        return _buildAILoadingState();
      }

      if (logic.groqError.value != null) {
        return _buildAIErrorState(logic.groqError.value!);
      }

      if (groq == null) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF7c3aed).withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF7c3aed).withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAIHeader(),
            const SizedBox(height: 20),
            if (groq.plantingStrategy.isNotEmpty)
              _aiInsightCard(
                icon: Icons.lightbulb_rounded,
                title: 'Strategic Approach',
                content: groq.plantingStrategy,
                color: const Color(0xFF7c3aed),
              ),
            if (groq.soilInsight.isNotEmpty)
              _aiInsightCard(
                icon: Icons.terrain_rounded,
                title: 'Soil & Ecosystem',
                content: groq.soilInsight,
                color: const Color(0xFF0ea5e9),
              ),
            if (groq.bestTimeToPlant.isNotEmpty)
              _aiInsightCard(
                icon: Icons.schedule_rounded,
                title: 'Optimal Planting Window',
                content: groq.bestTimeToPlant,
                color: const Color(0xFFf59e0b),
              ),
            if (groq.species.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('RECOMMENDED SPECIES',
                  style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey[400],
                      letterSpacing: 1.2)),
              const SizedBox(height: 12),
              ...groq.species.map((sp) => _speciesCard(sp)),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildAILoadingState() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF7c3aed).withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              color: Color(0xFF7c3aed),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          Text('Consulting Umeed AI...',
              style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          const SizedBox(height: 4),
          Text('Generating localized planting advice',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildAIErrorState(String error) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFfef2f2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFfee2e2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: Color(0xFFef4444), size: 32),
          const SizedBox(height: 12),
          Text('AI Insights Unavailable',
              style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFb91c1c))),
          const SizedBox(height: 4),
          Text(error,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 12, color: const Color(0xFF991b1b))),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: logic.retryGroqAnalysis,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFef4444),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Planting Recommendations',
            style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87)),
        const SizedBox(height: 4),
        Text('AI-assisted analysis based on local conditions',
            style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.black54,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _aiInsightCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        final isWide = constraints.maxWidth > 300;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: isWide ? 18 : 16, color: color),
            SizedBox(width: isWide ? 12 : 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.inter(
                          fontSize: isWide ? 12 : 11,
                          fontWeight: FontWeight.bold,
                          color: color)),
                  const SizedBox(height: 4),
                  Text(content,
                      style: GoogleFonts.inter(
                          fontSize: isWide ? 13 : 12,
                          color: Colors.black87,
                          height: 1.5,
                          fontWeight: FontWeight.w400)),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _speciesCard(RecommendedSpecies sp) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFf0fdf4),
        borderRadius: BorderRadius.circular(18),
        border:
            Border.all(color: const Color(0xFF86efac).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF16a34a),
                  borderRadius: BorderRadius.circular(10),
                ),
                child:
                    const Icon(Icons.park_rounded, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LayoutBuilder(builder: (context, constraints) {
                      return Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(sp.name,
                              style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87)),
                          if (sp.localName.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text('(${sp.localName})',
                                style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: const Color(0xFF16a34a),
                                    fontWeight: FontWeight.w500)),
                          ],
                        ],
                      );
                    }),
                  ],
                ),
              ),
              _buildCareBadge(sp.careLevel),
            ],
          ),
          const SizedBox(height: 12),
          Text(sp.reason,
              style: GoogleFonts.inter(
                  fontSize: 12,
                  color: Colors.black54,
                  height: 1.5,
                  fontWeight: FontWeight.w400)),
        ],
      ),
    );
  }

  Widget _buildCareBadge(String level) {
    final Color color;
    switch (level.toLowerCase()) {
      case 'easy':
        color = const Color(0xFF16a34a);
        break;
      case 'hard':
        color = const Color(0xFFef4444);
        break;
      default:
        color = const Color(0xFFf59e0b);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        level,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _recommendationBottomSheet({
    required BuildContext context,
    required PlantingRecommendation rec,
  }) {
    const green = Color(0xFF16a34a);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('#${rec.rank} Best Spot',
                    style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Score: ${rec.suitabilityScore.toStringAsFixed(0)}/100',
                          style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87),
                        ),
                        _priorityBadge(rec.priority),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tree: ${rec.treePercentage.toStringAsFixed(1)}% • Built: ${rec.builtUpPercentage.toStringAsFixed(1)}%',
                      style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.black45),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: logic.clearRecommendation,
                child: const Icon(Icons.close, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Score breakdown
          Text('Score Breakdown',
              style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[500],
                  letterSpacing: 1.0)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _scoreBox('Land', rec.scoreBreakdown.landScore, const Color(0xFF16a34a)),
              _scoreBox('Soil', rec.scoreBreakdown.soilScore, const Color(0xFF0284c7)),
              _scoreBox('Climate', rec.scoreBreakdown.climateScore, const Color(0xFFf59e0b)),
              _scoreBox('Terrain', rec.scoreBreakdown.terrainScore, const Color(0xFF7c3aed)),
            ],
          ),
          const SizedBox(height: 16),
          if (rec.reasons.isNotEmpty) ...[
            Text('Why This Spot?',
                style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[500],
                    letterSpacing: 1.0)),
            const SizedBox(height: 8),
            ...rec.reasons.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle, size: 16, color: Color(0xFF16a34a)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(r,
                            style: GoogleFonts.inter(
                                fontSize: 12, color: Colors.black87))),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

Widget _priorityBadge(String priority) {
  final color = priority.toUpperCase() == 'HIGH'
      ? const Color(0xFFef4444)
      : priority.toUpperCase() == 'MEDIUM'
          ? const Color(0xFFf59e0b)
          : const Color(0xFF10b981);

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withValues(alpha: 0.2)),
    ),
    child: Text(
      priority,
      style: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w900,
        color: color,
      ),
    ),
  );
}

  Widget _scoreBox(String label, double score, Color color) {
    return Container(
      // Use constrained width to allow Wrap to flow appropriately
      width: 65,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(score.toStringAsFixed(0),
              style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: _sidebarWidth,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.98),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(10, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSidebarHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sidebarSection(
                    title: 'VISUAL LAYERS',
                    icon: Icons.layers_outlined,
                    child: Column(
                      children: [
                        _buildLayerOption('Default View', MapType.normal),
                        _buildLayerOption('Satellite Imagery', MapType.satellite),
                        _buildLayerOption('Terrain Map', MapType.terrain),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sidebarSection(
                    title: 'ENVIRONMENTAL OVERLAYS',
                    icon: Icons.public_outlined,
                    child: Obx(() => Column(
                          children: [
                            _buildToggleOption(
                              'ESA WorldCover',
                              logic.isWorldCoverEnabled.value,
                              (val) => logic.toggleWorldCoverLayer(val),
                            ),
                            if (logic.isWorldCoverEnabled.value)
                              _buildOpacitySlider(),
                          ],
                        )),
                  ),
                  const SizedBox(height: 20),
                  _sidebarSection(
                    title: 'ANALYSIS SETTINGS',
                    icon: Icons.radar_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Detection Radius',
                            style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black54)),
                        const SizedBox(height: 12),
                        Obx(() => Row(
                              children: AnalysisRadius.values.map((r) {
                                final isSelected = logic.selectedTreeRadius.value == r;
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () => logic.selectTreeCoverRadius(r),
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF10b981)
                                            : const Color(0xFFf8fafc),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: isSelected
                                                ? const Color(0xFF10b981)
                                                : Colors.grey.shade200),
                                      ),
                                      child: Center(
                                        child: Text(
                                          r.label,
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? Colors.white
                                                : Colors.black54,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildTreeModeToggle(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 20),
      decoration: const BoxDecoration(
        color: Color(0xFF047857),
        borderRadius: BorderRadius.only(topRight: Radius.circular(32)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF047857), Color(0xFF065f46)],
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.settings_suggest_rounded,
                color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Smart Map',
                    style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                Text('Configurations',
                    style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.grey[400]),
            const SizedBox(width: 8),
            Text(title,
                style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.grey[400],
                    letterSpacing: 1.2)),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFf8fafc),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildOpacitySlider() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 16, color: Colors.black12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: logic.toggleWorldCoverLegend,
                child: Text(
                  logic.showWorldCoverLegend.value ? 'Hide Legend' : 'Show Legend',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF10b981),
                  ),
                ),
              ),
              Text(
                '${(logic.esaOpacity.value * 100).toStringAsFixed(0)}% Opacity',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              activeTrackColor: const Color(0xFF10b981),
              inactiveTrackColor: Colors.grey[200],
              thumbColor: const Color(0xFF10b981),
              overlayColor: const Color(0xFF10b981).withValues(alpha: 0.1),
            ),
            child: Slider(
              value: logic.esaOpacity.value,
              min: 0.0,
              max: 1.0,
              onChanged: (val) => logic.setEsaOpacity(val),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTreeModeToggle() {
    return Obx(() {
      final isEnabled = logic.isTreeCoverMode.value;
      return GestureDetector(
        onTap: logic.toggleTreeCoverMode,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isEnabled ? const Color(0xFF10b981) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: isEnabled ? const Color(0xFF10b981) : const Color(0xFF10b981)),
            boxShadow: isEnabled
                ? [
                    BoxShadow(
                        color: const Color(0xFF10b981).withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5))
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isEnabled ? 'Exit Analysis Mode' : 'Start Smart Analysis',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isEnabled ? Colors.white : const Color(0xFF10b981),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }


  Widget _tcRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(label,
                style: GoogleFonts.inter(fontSize: 11, color: Colors.black54),
                overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Text(value,
              style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildWorldCoverLegend() {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ESA WorldCover 2021',
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              GestureDetector(
                onTap: logic.toggleWorldCoverLegend,
                child: const Icon(Icons.close, size: 14, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _legendItem(const Color(0xFF006400), 'Tree cover'),
          _legendItem(const Color(0xFFffbb22), 'Shrubland'),
          _legendItem(const Color(0xFFffff4c), 'Grassland'),
          _legendItem(const Color(0xFFf096ff), 'Cropland'),
          _legendItem(const Color(0xFFfa0000), 'Built-up'),
          _legendItem(const Color(0xFFb4b4b4), 'Bare/sparse'),
          _legendItem(const Color(0xFFf0f0f0), 'Snow/ice'),
          _legendItem(const Color(0xFF0064c8), 'Water bodies'),
          _legendItem(const Color(0xFF0096a0), 'Herbaceous wetland'),
          _legendItem(const Color(0xFF00cf75), 'Mangroves'),
          _legendItem(const Color(0xFFfae6a0), 'Moss and lichen'),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopRecommendationsCard(List<PlantingRecommendation> recommendations) {
    if (recommendations.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.analytics_outlined,
                  size: 18, color: Color(0xFF10b981)),
              const SizedBox(width: 8),
              Text(
                'Top Recommended Locations',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        ...recommendations.map((rec) {
          final medal = rec.rank == 1 ? '🥇' : rec.rank == 2 ? '🥈' : '🥉';
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey[200]!),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Text(medal, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Location ${rec.rank}: [${rec.center.lat.toStringAsFixed(4)}, ${rec.center.lon.toStringAsFixed(4)}]',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Score: ${rec.suitabilityScore.toStringAsFixed(0)}/100',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF10b981),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Reason: ${rec.reasons.isNotEmpty ? rec.reasons.first : "High priority zone"}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Colors.black54,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF10b981)),
                  onPressed: () => logic.selectRecommendation(rec),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _PulseCircle extends StatefulWidget {
  const _PulseCircle({Key? key}) : super(key: key);

  @override
  State<_PulseCircle> createState() => _PulseCircleState();
}

class _PulseCircleState extends State<_PulseCircle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF10b981).withValues(alpha: 1 - _controller.value),
              width: 4 * (1 - _controller.value),
            ),
          ),
          child: Center(
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Color(0xFF10b981),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}



