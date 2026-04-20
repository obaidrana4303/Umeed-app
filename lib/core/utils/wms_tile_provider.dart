import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class WMSTileProvider extends TileProvider {
  final String urlTemplate;
  final String? fallbackUrlTemplate;
  final int tileSize;

  WMSTileProvider({
    required this.urlTemplate,
    this.fallbackUrlTemplate,
    this.tileSize = 256,
  });

  @override
  Future<Tile> getTile(int x, int y, int? zoom) async {
    if (zoom == null) return TileProvider.noTile;

    final String bbox = _computeBbox(x, y, zoom);

    // Try primary URL first
    final Tile? primary = await _fetchTile(
      urlTemplate.replaceAll('{bbox}', bbox),
    );
    if (primary != null) return primary;

    // Try fallback URL if provided
    if (fallbackUrlTemplate != null) {
      final Tile? fallback = await _fetchTile(
        fallbackUrlTemplate!.replaceAll('{bbox}', bbox),
      );
      if (fallback != null) return fallback;
    }

    return TileProvider.noTile;
  }

  Future<Tile?> _fetchTile(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        return Tile(tileSize, tileSize, response.bodyBytes);
      }
      debugPrint('WMSTileProvider: HTTP ${response.statusCode} → $url');
    } catch (e) {
      debugPrint('WMSTileProvider: fetch error — $e');
    }
    return null;
  }

  String _computeBbox(int x, int y, int zoom) {
    final double n = pow(2.0, zoom).toDouble();

    // Tile boundaries in geographic coordinates
    final double lon1 = x / n * 360.0 - 180.0;
    final double lon2 = (x + 1) / n * 360.0 - 180.0;
    final double lat1 = _tileToLat(y, n);       // northern edge
    final double lat2 = _tileToLat(y + 1, n);   // southern edge

    // Convert WGS84 degrees → EPSG:3857 meters
    final double minX = lon1 * 20037508.34 / 180.0;
    final double maxX = lon2 * 20037508.34 / 180.0;
    final double minY = _latToMercatorY(lat2);   // south = min
    final double maxY = _latToMercatorY(lat1);   // north = max

    return '$minX,$minY,$maxX,$maxY';
  }

  double _tileToLat(int y, double n) {
    return atan(_sinh(pi * (1.0 - 2.0 * y / n))) * 180.0 / pi;
  }

  double _latToMercatorY(double latDeg) {
    final double latRad = latDeg * pi / 180.0;
    return log(tan(latRad / 2.0 + pi / 4.0)) * 20037508.34 / pi;
  }

  double _sinh(double x) => (exp(x) - exp(-x)) / 2.0;
}
