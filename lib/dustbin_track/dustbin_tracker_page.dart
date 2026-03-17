import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DustbinTrackingPage extends StatefulWidget {
  @override
  _DustbinTrackingPageState createState() => _DustbinTrackingPageState();
}

class _DustbinTrackingPageState extends State<DustbinTrackingPage> {
  GoogleMapController? _mapController;
  Location _location = Location();
  LatLng _currentPosition = LatLng(21.1712, 72.8313); // Default location (Surat)
  BitmapDescriptor? _userMarker;
  BitmapDescriptor? _dustbinMarker;
  Map<MarkerId, String> _markerDistances = {};
  Set<Marker> _markers = {};

  final List<Map<String, dynamic>> _dustbinLocations = [
    {"pos": LatLng(21.1702, 72.8311), "name": "Dustbin - Ring Road"},
    {"pos": LatLng(21.1895, 72.7933), "name": "Dustbin - Adajan"},
    {"pos": LatLng(21.2141, 72.8647), "name": "Dustbin - Varachha"},
    {"pos": LatLng(21.1666, 72.7766), "name": "Dustbin - Vesu"},
  ];

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  /// Initialize the map by setting markers and fetching user location
  Future<void> _initializeMap() async {
    await _setCustomMarkers();
    // await _getUserLocation();
    _calculateDistancesAndSetMarkers();
  }

  /// Fetch user location and update state with animation
  Future<void> _getUserLocation() async {
    try {
      var userLocation = await _location.getLocation();
      LatLng newPosition = LatLng(userLocation.latitude!, userLocation.longitude!);

      setState(() {
        _currentPosition = newPosition;
      });

      // Animate camera to new location
      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: newPosition,
              zoom: 16, // Smooth zoom-in effect
              tilt: 45, // Adds a 3D tilt effect
              bearing: 30, // Slight rotation for a dynamic feel
            ),
          ),
        );
      }
    } catch (e) {
      print("Error fetching user location: $e");
    }
  }

  /// Set custom markers for user and dustbins
  Future<void> _setCustomMarkers() async {
    _userMarker = await BitmapDescriptor.fromAssetImage(
      ImageConfiguration(size: Size(48, 48)),
      'assets/loaction_user.png',
    );

    _dustbinMarker = await BitmapDescriptor.fromAssetImage(
      ImageConfiguration(size: Size(48, 48)),
      'assets/dustbin.png',
    );

    setState(() {}); // Refresh UI after loading markers
  }

  /// Calculate distances and place markers on the map
  Future<void> _calculateDistancesAndSetMarkers() async {
    Set<Marker> markers = {};

    // Add user location marker
    if (_userMarker != null) {
      markers.add(
        Marker(
          markerId: MarkerId("user_location"),
          position: _currentPosition,
          icon: _userMarker!,
          infoWindow: InfoWindow(title: "Your Location"),
        ),
      );
    }

    // Calculate distances for dustbins and set markers
    for (var dustbin in _dustbinLocations) {
      LatLng pos = dustbin['pos'];
      String name = dustbin['name'];
      MarkerId markerId = MarkerId(pos.toString());

      double distance = await _fetchDistanceFromOSRM(_currentPosition, pos);
      String distanceText = distance == -1.0
          ? "Error fetching distance."
          : "📍 Distance: ${distance.toStringAsFixed(2)} km";

      _markerDistances[markerId] = distanceText;

      markers.add(
        Marker(
          markerId: markerId,
          position: pos,
          icon: _dustbinMarker!,
          infoWindow: InfoWindow(
            title: name,
            snippet: distanceText,
          ),
        ),
      );
    }

    setState(() {
      _markers = markers;
    });
  }

  /// Fetch distance between two points using OSRM API
  Future<double> _fetchDistanceFromOSRM(LatLng start, LatLng end) async {
    String url =
        "http://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?overview=false";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        double distanceMeters = data['routes'][0]['distance'];
        return distanceMeters / 1000; // Convert to km
      } else {
        return -1.0; // Error case
      }
    } catch (e) {
      print("Error fetching distance: $e");
      return -1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFC8E6C9),
      appBar: AppBar(
        backgroundColor: Color(0xFF3D8842),
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white, // Contrast color
              shape: BoxShape.circle, // Rounded button
              boxShadow: [
                BoxShadow(
                  color: Colors.black26, // Soft shadow
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(Icons.arrow_back, color: Color(0xFF3D8842), size: 26),
            ),
          ),
        ),
        title: Text(
          "Dustbin Tracking",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
            fontFamily: 'Metropolis',
          ),
        ),
        centerTitle: true,
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: _currentPosition,
          zoom: 14,
        ),
        markers: _markers,
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
      ),
    );
  }
}
