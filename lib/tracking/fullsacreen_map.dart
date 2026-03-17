import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'dart:math';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class FullScreenMapPage extends StatefulWidget {
  final LatLng currentPosition;
  final Set<Marker> truckMarkers;
  final Map<String, String>? truckDetails;

  const FullScreenMapPage({
    required this.currentPosition,
    required this.truckMarkers,
    this.truckDetails,
  });

  @override
  _FullScreenMapPageState createState() => _FullScreenMapPageState();
}

class _FullScreenMapPageState extends State<FullScreenMapPage> {
  late GoogleMapController _mapController;
  late Location _location;
  LatLng _userLocation = LatLng(21.1802, 72.8155); 
  double? _distance;
  int? _estimatedTime;
  String _mapStyle = "";
  bool _isLoading = true;

  late BitmapDescriptor _truckIcon;
  late BitmapDescriptor _userIcon;

  @override
  void initState() {
    super.initState();
    _location = Location();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadCustomMarkers();
    await _getUserLocation();
    setState(() => _isLoading = false);
  }

  Future<void> _loadCustomMarkers() async {
    _truckIcon = await BitmapDescriptor.fromAssetImage(
      ImageConfiguration(size: Size(120, 120)),
      'assets/truck.png', // Assuming this exists or using default if not found
    );
    _userIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure);
  }

  Future<void> _getUserLocation() async {
    try {
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) return;
      }

      PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) return;
      }

      LocationData locationData = await _location.getLocation();
      setState(() {
        _userLocation = LatLng(locationData.latitude!, locationData.longitude!);
        if (widget.truckDetails != null) {
          // Dummy logic: assume truck is 2km away if no pos given
          _distance = 2.4; 
          _estimatedTime = 12;
        }
      });
    } catch (e) {
      print("Location error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.green[700]!;

    return Scaffold(
      body: Stack(
        children: [
          _isLoading 
            ? Center(child: CircularProgressIndicator(color: themeColor))
            : GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: widget.currentPosition,
                  zoom: 15,
                  tilt: 45,
                ),
                markers: _buildMarkers(),
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapType: MapType.normal,
                onMapCreated: (controller) {
                  _mapController = controller;
                  _setMapStyle();
                },
              ),

          // **Floating Back Button**
          Positioned(
            top: 50,
            left: 20,
            child: FadeInLeft(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Icon(Icons.arrow_back_ios_new, color: themeColor, size: 20),
                ),
              ),
            ),
          ),

          // **Floating Recenter Button**
          Positioned(
            top: 110,
            left: 20,
            child: FadeInLeft(
              delay: Duration(milliseconds: 200),
              child: GestureDetector(
                onTap: () {
                  _mapController.animateCamera(CameraUpdate.newLatLngZoom(widget.currentPosition, 16));
                },
                child: Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Icon(Icons.my_location, color: themeColor, size: 20),
                ),
              ),
            ),
          ),

          // **Bottom Info Panel (Premium Overhauled)**
          Positioned(
            bottom: 30,
            left: 15,
            right: 15,
            child: FadeInUp(
              child: Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, offset: Offset(0, 10)),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle Bar
                    Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(2))),
                    SizedBox(height: 20),
                    
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(FontAwesomeIcons.truckFront, color: themeColor, size: 28),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.truckDetails?['truck'] ?? "GJ-05-SMC-101",
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(color: Colors.greenAccent[700], shape: BoxShape.circle),
                                  ),
                                  SizedBox(width: 6),
                                  Text("On Route • ${widget.truckDetails?['area'] ?? 'Surat'}", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "${_estimatedTime ?? 15} min",
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: themeColor),
                            ),
                            Text("Away", style: TextStyle(color: Colors.grey[400], fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 25),
                    
                    // Driver Info Row
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.blue[50],
                          child: Icon(Icons.person, color: Colors.blue[400], size: 20),
                        ),
                        SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.truckDetails?['driver'] ?? "Rajesh Bhai", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text("Professional Driver • 4.9 ★", style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                          ],
                        ),
                        Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(8)),
                          child: Text("SMC Certified", style: TextStyle(color: Colors.orange[800], fontSize: 10, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),

                    SizedBox(height: 25),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {},
                            icon: Icon(Icons.call, size: 18),
                            label: Text("Contact Info", style: TextStyle(fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: themeColor,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              elevation: 0,
                            ),
                          ),
                        ),
                        SizedBox(width: 15),
                        Container(
                          height: 50,
                          width: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(Icons.info_outline, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Set<Marker> _buildMarkers() {
    return {
      Marker(
        markerId: MarkerId("user"),
        position: _userLocation,
        icon: _userIcon,
        infoWindow: InfoWindow(title: "My Home"),
      ),
      Marker(
        markerId: MarkerId("truck"),
        position: widget.currentPosition,
        icon: _truckIcon,
        rotation: 45, // Add some dynamic rotation
        infoWindow: InfoWindow(title: "SMC Collection Truck"),
      ),
      ...widget.truckMarkers,
    };
  }

  void _setMapStyle() {
    // Premium map silver style
    _mapController.setMapStyle('''
[
  {
    "elementType": "geometry",
    "stylers": [{"color": "#f5f5f5"}]
  },
  {
    "elementType": "labels.icon",
    "stylers": [{"visibility": "off"}]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#616161"}]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [{"color": "#f5f5f5"}]
  },
  {
    "featureType": "administrative.land_parcel",
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#bdbdbd"}]
  },
  {
    "featureType": "poi",
    "elementType": "geometry",
    "stylers": [{"color": "#eeeeee"}]
  },
  {
    "featureType": "poi",
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#757575"}]
  },
  {
    "featureType": "road",
    "elementType": "geometry",
    "stylers": [{"color": "#ffffff"}]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [{"color": "#c9c9c9"}]
  },
  {
    "featureType": "water",
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#9e9e9e"}]
  }
]
''');
  }
}
