import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/core/utils/wms_tile_provider.dart';
import 'package:umeed_app/data/models/tree_cover_model.dart';
import 'package:umeed_app/data/models/groq_recommendation.dart';
import 'package:umeed_app/data/services/tree_cover_service.dart';
import 'package:umeed_app/data/services/groq_service.dart';
import 'package:umeed_app/data/services/map_service.dart';
import 'package:umeed_app/data/services/local_recommendation_service.dart';
import 'package:umeed_app/data/models/planting_record_model.dart';
import 'package:umeed_app/data/services/activity_logger_service.dart';

class SmartMapLogic extends GetxController {
  bool get isOrganizer => UserController.to.user?.role == 'Organizer';
  GoogleMapController? mapController;
  final Rx<LatLng> currentLocation =
      const LatLng(31.5204, 74.3587).obs; // Default: Lahore
  final RxSet<Marker> markers = <Marker>{}.obs;
  final RxSet<Circle> circles = <Circle>{}.obs;
  final RxSet<TileOverlay> tileOverlays = <TileOverlay>{}.obs;
  final RxBool isLoading = true.obs;

  // Tree Cover Analysis State
  final RxBool isTreeCoverMode = false.obs;
  final Rx<AnalysisRadius> selectedTreeRadius = AnalysisRadius.oneKm.obs;
  final Rx<TreeCoverResult> treeCoverResult = TreeCoverResult.initial().obs;
  final RxSet<Polygon> treeCoverPolygons = <Polygon>{}.obs;
  final Rx<GridFeature?> selectedCell = Rx<GridFeature?>(null);

  // Analysis Summary visibility
  final RxBool showAnalysisSummary = true.obs;

  // Planting Recommendations State
  final RxBool showOnlyRecommendations = true.obs;
  final Rx<PlantingRecommendation?> selectedRecommendation =
      Rx<PlantingRecommendation?>(null);
  final RxList<PlantingRecommendation> topRecommendations =
      <PlantingRecommendation>[].obs;

  // Suggestion State
  final RxList<Map<String, dynamic>> searchPredictions = <Map<String, dynamic>>[].obs;
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  Timer? _searchDebounce;

  // Groq AI State
  final Rx<GroqRecommendation?> groqRecommendation =
      Rx<GroqRecommendation?>(null);
  final RxBool isLoadingGroq = false.obs;
  final RxnString groqError = RxnString(null);

  // Planting Mode State
  final Rx<LatLng?> selectedPlantingLocation = Rx<LatLng?>(null);
  final RxBool isPlantingModeActive = false.obs;

  final TreeCoverService _treeCoverService = TreeCoverService();
  final GroqService _groqService = GroqService();
  final MapService _mapService = MapService();

  // UI State
  final Rx<MapType> currentMapType = MapType.normal.obs;
  final RxBool isLayerMenuOpen = false.obs;
  final RxBool isWorldCoverEnabled = false.obs;
  final RxBool showWorldCoverLegend = true.obs;
  final RxDouble esaOpacity = 0.8.obs;
  final RxString activeZoneId = ''.obs;
  final RxList<String> organizerCampaignIds = <String>[].obs;
  StreamSubscription? _treeSubscription;

  void setMapType(MapType type) {
    currentMapType.value = type;
    isLayerMenuOpen.value = false;
  }

  @override
  void onInit() {
    super.onInit();
    _checkLocationPermission();
    _initRoleBasedData();
    ActivityLoggerService.instance.logActivity('map_viewed');
  }

  Future<void> _initRoleBasedData() async {
    if (isOrganizer) {
      await _fetchOrganizerCampaigns();
    }
    _listenToPlantedTrees();
  }

  Future<void> _fetchOrganizerCampaigns() async {
    final uid = UserController.to.user?.uid;
    if (uid == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('campaigns')
          .where('createdBy', isEqualTo: uid)
          .get();
      
      organizerCampaignIds.value = snapshot.docs.map((doc) => doc.id).toList();
      debugPrint('WAVE: Organizer has ${organizerCampaignIds.length} campaigns');
    } catch (e) {
      debugPrint('WAVE_ERROR: Failed to fetch organizer campaigns: $e');
    }
  }

  @override
  void onClose() {
    _treeSubscription?.cancel();
    _searchDebounce?.cancel();
    searchController.dispose();
    mapController?.dispose();
    super.onClose();
  }

  void toggleLayerMenu() {
    isLayerMenuOpen.value = !isLayerMenuOpen.value;
  }

  void dismissAnalysisSummary() {
    showAnalysisSummary.value = false;
  }

  void toggleWorldCoverLayer(bool enabled) {
    isWorldCoverEnabled.value = enabled;
    if (enabled) {
      // Clear existing to ensure refresh
      tileOverlays.removeWhere(
          (overlay) => overlay.tileOverlayId.value == 'esa_worldcover');

      final tileOverlay = TileOverlay(
        tileOverlayId: const TileOverlayId('esa_worldcover'),
        tileProvider: WMSTileProvider(
          // Using WMS 1.1.1 for better BBOX coordinate order compatibility (x,y)
          urlTemplate:
              'https://services.terrascope.be/wms/v2?SERVICE=WMS&REQUEST=GetMap&LAYERS=WORLDCOVER_2021_MAP&STYLES=&FORMAT=image/png&TRANSPARENT=true&VERSION=1.1.1&WIDTH=256&HEIGHT=256&SRS=EPSG:3857&BBOX={bbox}',
          fallbackUrlTemplate:
              'https://services.terrascope.be/wms/v2?SERVICE=WMS&REQUEST=GetMap&LAYERS=WORLDCOVER_2020_MAP&STYLES=&FORMAT=image/png&TRANSPARENT=true&VERSION=1.1.1&WIDTH=256&HEIGHT=256&SRS=EPSG:3857&BBOX={bbox}',
        ),
        transparency: 1.0 - esaOpacity.value,
      );
      tileOverlays.add(tileOverlay);
    } else {
      tileOverlays.removeWhere(
          (overlay) => overlay.tileOverlayId.value == 'esa_worldcover');
    }
  }

  void setEsaOpacity(double value) {
    esaOpacity.value = value;
    if (isWorldCoverEnabled.value) {
      toggleWorldCoverLayer(true);
    }
  }

  void toggleWorldCoverLegend() {
    showWorldCoverLegend.value = !showWorldCoverLegend.value;
  }

  void setActiveZone(String zoneId) {
    if (activeZoneId.value == zoneId) {
      activeZoneId.value = '';
    } else {
      activeZoneId.value = zoneId;
    }
  }


  Future<void> _checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Get.snackbar('Error', 'Location services are disabled.');
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        Get.snackbar('Error', 'Location permissions are denied');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar('Error', 'Location permissions are permanently denied.');
      return;
    }

    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
      currentLocation.value = LatLng(position.latitude, position.longitude);
      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(currentLocation.value, 14),
      );
      isLoading.value = false;
    } catch (e) {
      Get.snackbar('Error', 'Failed to get location: $e');
      isLoading.value = false;
    }
  }

  void onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _mapService.onMapCreated(controller);
    if (!isLoading.value) {
      _mapService.showMarkers(markers);
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(currentLocation.value, 14),
      );
    }
  }

  void onMapTap(LatLng position) {
    if (isOrganizer) return;
    if (isPlantingModeActive.value) {
      clearPlantingMode();
      return;
    }
    if (isTreeCoverMode.value) {
      clearTreeCoverCell();
      clearRecommendation();
      return;
    }

    markers.add(
      Marker(
        markerId: MarkerId(position.toString()),
        position: position,
        infoWindow: InfoWindow(
          title: 'Selected Location',
          snippet: '${position.latitude}, ${position.longitude}',
        ),
      ),
    );
  }

  void handleMapLongPress(LatLng position) {
    if (isOrganizer) return;
    // Clear other overlays
    clearTreeCoverCell();
    clearRecommendation();
    isLayerMenuOpen.value = false;
    
    // Set planting location
    selectedPlantingLocation.value = position;
    isPlantingModeActive.value = true;
    
    // Smoothly animate map to the selected center
    mapController?.animateCamera(
      CameraUpdate.newLatLng(position),
    );
  }

  void clearPlantingMode() {
    isPlantingModeActive.value = false;
    selectedPlantingLocation.value = null;
  }

  // ─── Search & Autocomplete Methods ────────────────────────────────────────

  void searchPlaces(String query) {
    searchQuery.value = query;
    _searchDebounce?.cancel();
    
    if (query.isEmpty) {
      searchPredictions.clear();
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 500), () async {
      final results = await _mapService.getAutocomplete(query);
      searchPredictions.assignAll(results);
    });
  }

  Future<void> selectPrediction(Map<String, dynamic> prediction) async {
    final placeId = prediction['place_id'];
    final description = prediction['description'];
    
    // Clear predictions and keyboard
    searchPredictions.clear();
    searchQuery.value = prediction['structured_formatting']?['main_text'] ?? description;
    searchController.text = searchQuery.value;
    FocusManager.instance.primaryFocus?.unfocus();

    final location = await _mapService.getPlaceDetails(placeId);
    if (location != null) {
      // 1. Move Camera
      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(location, 15),
      );

      // 2. Add temporary search result marker
      final markerId = MarkerId('search_result_${DateTime.now().millisecondsSinceEpoch}');
      markers.add(
        Marker(
          markerId: markerId,
          position: location,
          infoWindow: InfoWindow(
            title: prediction['structured_formatting']?['main_text'] ?? 'Search Result',
            snippet: prediction['structured_formatting']?['secondary_text'] ?? '',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      );

      // 3. Set current location for analysis if needed
      currentLocation.value = location;

      // Log success
      ActivityLoggerService.instance.logActivity('location_searched', metadata: {
        'description': description,
        'lat': location.latitude,
        'lng': location.longitude,
      });

      // Show pulse effect at the location
      // (The UI already reacts to selectedPlantingLocation, but we might want a separate reactive field)
    }
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    searchPredictions.clear();
    FocusManager.instance.primaryFocus?.unfocus();
  }

  // ─── Tree Cover Analysis Methods ──────────────────────────────────────────

  void toggleTreeCoverMode() {
    isTreeCoverMode.value = !isTreeCoverMode.value;
    if (isTreeCoverMode.value) {
      isLayerMenuOpen.value = false;
      activeZoneId.value = '';
      showAnalysisSummary.value = true;
      groqRecommendation.value = null;
      _runTreeCoverAnalysis();
    } else {
      treeCoverResult.value = TreeCoverResult.initial();
      treeCoverPolygons.clear();
      circles.removeWhere((c) => c.circleId.value == 'tree_cover_boundary');
      _clearRecommendationMarkers();
      clearTreeCoverCell();
      clearRecommendation();
      groqRecommendation.value = null;
    }
  }

  void selectTreeCoverRadius(AnalysisRadius radius) {
    selectedTreeRadius.value = radius;
    if (isTreeCoverMode.value) {
      groqRecommendation.value = null;
      groqError.value = null;
      _runTreeCoverAnalysis();
    }
  }

  Future<void> _runTreeCoverAnalysis() async {
    treeCoverResult.value = TreeCoverResult.loading();
    treeCoverPolygons.clear();
    _clearRecommendationMarkers();
    clearTreeCoverCell();
    clearRecommendation();

    final result = await _treeCoverService.analyzeArea(
      latitude: currentLocation.value.latitude,
      longitude: currentLocation.value.longitude,
      radiusMeters: selectedTreeRadius.value.meters,
    );

    treeCoverResult.value = result;

    if (result.status == TreeCoverStatus.success && result.data != null) {
      _buildTreeCoverPolygons(result.data!);

      circles.removeWhere((c) => c.circleId.value == 'tree_cover_boundary');
      circles.add(
        Circle(
          circleId: const CircleId('tree_cover_boundary'),
          center: currentLocation.value,
          radius: selectedTreeRadius.value.meters.toDouble(),
          strokeColor: const Color(0xFF00C853),
          strokeWidth: 2,
          fillColor: const Color(0xFF00C853).withValues(alpha: 0.35),
        ),
      );

      // ✅ Calculate top recommendations locally for accurate coordinates
      final localRecs = LocalRecommendationService.getTopRecommendations(
        result.data!.gridAnalysis,
        topN: 4,
        centerLat: currentLocation.value.latitude,
        centerLon: currentLocation.value.longitude,
        radiusKm: selectedTreeRadius.value.meters / 1000.0,
      );

      // Replace server-side recommendations with locally calculated ones
      topRecommendations.assignAll(localRecs);
      _buildRecommendationMarkers(localRecs);

      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          currentLocation.value,
          _getZoomLevelForRadius(selectedTreeRadius.value),
        ),
      );

      // Auto-trigger Groq AI recommendations with real data
      _fetchGroqRecommendations(result.data!);

      // Log Activity
      ActivityLoggerService.instance.logActivity(
        'analysis_done',
        metadata: {
          'latitude': currentLocation.value.latitude,
          'longitude': currentLocation.value.longitude,
          'radius': selectedTreeRadius.value.meters,
          'tree_pct': result.data!.overallMetrics.treePercentage,
        },
      );
    }
  }

  Future<void> _fetchGroqRecommendations(TreeCoverResponse data) async {
    isLoadingGroq.value = true;
    groqError.value = null;
    try {
      final rec = await _groqService.getPlantingRecommendations(
        latitude: currentLocation.value.latitude,
        longitude: currentLocation.value.longitude,
        treeCoverPct: data.overallMetrics.treePercentage,
        builtUpPct: data.overallMetrics.builtUpPercentage,
        croplandPct: data.overallMetrics.croplandPercentage,
      );
      
      rec.fold(
        (error) {
          groqError.value = error;
          groqRecommendation.value = null;
        },
        (success) {
          groqRecommendation.value = success;
          groqError.value = null;
        },
      );
    } catch (e) {
      groqError.value = 'Local Logic Error: ${e.toString()}';
    } finally {
      isLoadingGroq.value = false;
    }
  }

  void retryGroqAnalysis() {
    final res = treeCoverResult.value;
    if (res.status == TreeCoverStatus.success && res.data != null) {
      _fetchGroqRecommendations(res.data!);
    }
  }

  double _getZoomLevelForRadius(AnalysisRadius radius) {
    switch (radius) {
      case AnalysisRadius.halfKm:
        return 15.0;
      case AnalysisRadius.oneKm:
        return 14.0;
      case AnalysisRadius.twoKm:
        return 13.0;
    }
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    return Color(int.parse(hex, radix: 16));
  }

  void _buildTreeCoverPolygons(TreeCoverResponse data) {
    final Set<Polygon> newPolygons = {};
    for (var feature in data.gridAnalysis.features) {
      final List<LatLng> points = feature.geometry.coordinates[0].map((coord) {
        return LatLng(coord[1], coord[0]);
      }).toList();

      final props = feature.properties;
      final isRecommended =
          data.topRecommendations.any((r) => r.id == feature.id);

      if (showOnlyRecommendations.value && !isRecommended) {
        continue;
      }

      final fillColor = isRecommended
          ? const Color(0xFF00C853).withValues(alpha: 0.35)
          : _hexToColor(props.color).withValues(alpha: 0.45);
      final strokeColor =
          isRecommended ? const Color(0xFF00C853) : _hexToColor(props.color);
      final strokeWidth = isRecommended ? 3 : 1;
      final int zIndexInt = isRecommended ? 5 : 1;

      newPolygons.add(
        Polygon(
          polygonId: PolygonId('grid_${feature.id}'),
          points: points,
          fillColor: fillColor,
          strokeColor: strokeColor,
          strokeWidth: strokeWidth,
          zIndex: zIndexInt,
          consumeTapEvents: true,
          onTap: () {
            selectedCell.value = feature;
          },
        ),
      );
    }
    treeCoverPolygons.assignAll(newPolygons);
  }

  void _buildRecommendationMarkers(List<PlantingRecommendation> recommendations) {
    _clearRecommendationMarkers();
    final Set<Marker> newMarkers = {};
    for (var rec in recommendations) {
      final hue = _hexToHue(rec.color);
      newMarkers.add(
        Marker(
          markerId: MarkerId('rec_${rec.rank}'),
          position: LatLng(rec.center.lat, rec.center.lon),
          icon: BitmapDescriptor.defaultMarkerWithHue(hue),
          infoWindow: InfoWindow(
            title: '#${rec.rank} ${rec.priority} Priority Spot',
            snippet:
                'Score: ${rec.suitabilityScore.toStringAsFixed(0)}/100 • ${rec.treePercentage.toStringAsFixed(1)}% Tree Cover',
          ),
          onTap: () => selectRecommendation(rec),
          zIndexInt: (10 + rec.rank),
        ),
      );
    }
    markers.addAll(newMarkers);
  }

  double _hexToHue(String hex) {
    try {
      final color = _hexToColor(hex);
      final hsv = HSVColor.fromColor(color);
      return hsv.hue;
    } catch (_) {
      return BitmapDescriptor.hueGreen;
    }
  }

  void _clearRecommendationMarkers() {
    markers.removeWhere((m) => m.markerId.value.startsWith('rec_'));
  }

  void clearTreeCoverCell() {
    selectedCell.value = null;
  }

  void toggleRecommendationsOnly() {
    showOnlyRecommendations.value = !showOnlyRecommendations.value;
    final res = treeCoverResult.value;
    if (res.status == TreeCoverStatus.success && res.data != null) {
      _buildTreeCoverPolygons(res.data!);
    }
  }

  void selectRecommendation(PlantingRecommendation rec) {
    selectedRecommendation.value = rec;
    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
          LatLng(rec.center.lat, rec.center.lon), 16.0),
    );
  }

  void clearRecommendation() {
    selectedRecommendation.value = null;
  }

  void shareTreeCoverResults() {
    final res = treeCoverResult.value;
    if (res.status != TreeCoverStatus.success || res.data == null) return;

    final metrics = res.data!.overallMetrics;
    final text = '🌳 Tree Cover Analysis around me:\n'
        '• Trees: ${metrics.treePercentage.toStringAsFixed(1)}%\n'
        '• Built-up: ${metrics.builtUpPercentage.toStringAsFixed(1)}%\n'
        '• Cropland: ${metrics.croplandPercentage.toStringAsFixed(1)}%\n\n'
        'Analyzed using Umeed App 🌱';

    Share.share(text);
  }

  void _listenToPlantedTrees() {
    _treeSubscription = FirebaseFirestore.instance
        .collection('planting_records')
        .where('isAlive', isEqualTo: true)
        .snapshots()
        .listen((snapshot) {
      final newMarkers = snapshot.docs.map((doc) {
        final record = PlantingRecordModel.fromFirestore(doc);
        
        // Role-based filtering
        if (isOrganizer && !organizerCampaignIds.contains(record.campaignId)) {
          return null;
        }

        double hue = BitmapDescriptor.hueGreen;
        final health = record.healthStatus.toLowerCase();
        if (health == 'sick') hue = BitmapDescriptor.hueOrange;
        if (health == 'dead') hue = BitmapDescriptor.hueRed;

        return Marker(
          markerId: MarkerId('tree_${record.recordID}'),
          position: LatLng(record.latitude, record.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(hue),
          onTap: () => _showPlantInfo(record),
        );
      }).whereType<Marker>().toSet();

      // Keep existing non-tree markers if any
      markers.removeWhere((m) => m.markerId.value.startsWith('tree_'));
      markers.addAll(newMarkers);
    }, onError: (e) => debugPrint('Error listening to trees: $e'));
  }

  void _showPlantInfo(PlantingRecordModel record) {
    final species = record.species.isEmpty ? 'Unknown Tree' : record.species;
    final health = record.healthStatus;
    final height = record.initialHeight;
    final date = record.datePlanted;
    final photo = record.photoUrl;

    Get.bottomSheet(
      SafeArea(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '🌳 $species',
                            style: GoogleFonts.outfit(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Planted on ${record.locationName}',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildHealthIndicator(health),
                  ],
                ),
                const SizedBox(height: 20),
                if (photo != null && photo.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      photo,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    _infoTile(Icons.calendar_today_rounded, 'Date',
                        '${date.day}/${date.month}/${date.year}'),
                    const SizedBox(width: 12),
                    _infoTile(Icons.height_rounded, 'Initial Height', '${height.toStringAsFixed(1)} cm'),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10b981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text('Close',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  Widget _buildHealthIndicator(String health) {
    final color = health.toLowerCase() == 'healthy'
        ? Colors.green
        : health.toLowerCase() == 'sick'
            ? Colors.orange
            : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: color, size: 8),
          const SizedBox(width: 6),
          Text(
            health.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: Colors.grey[400]),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            Text(value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

