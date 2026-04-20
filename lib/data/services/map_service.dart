import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'secrets.dart';

class MapService {
  GoogleMapController? _mapController;
  final String _apiKey = Secrets.googleMapsApiKey;

  GoogleMapController? get mapController => _mapController;

  void onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  Future<List<Map<String, dynamic>>> getAutocomplete(String query) async {
    if (query.isEmpty) return [];
    
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$query&key=$_apiKey&language=en'
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['predictions'] ?? []);
      }
    } catch (e) {
      print('WAVE: Autocomplete Error: $e');
    }
    return [];
  }

  Future<LatLng?> getPlaceDetails(String placeId) async {
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=geometry&key=$_apiKey'
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final location = data['result']['geometry']['location'];
        return LatLng(location['lat'], location['lng']);
      }
    } catch (e) {
      print('WAVE: Place Details Error: $e');
    }
    return null;
  }

  // UML Methods
  Future<void> loadBaseMap() async {
    // Logic to reload map
  }

  void overlayTreeMask(Set<Polygon> polygons) {
    // Logic to update map overlays
  }

  void showMarkers(Set<Marker> markers) {
    // Logic to update markers on the map
  }
}
