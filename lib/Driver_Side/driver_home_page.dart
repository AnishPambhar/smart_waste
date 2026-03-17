import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:http/http.dart' as http;

class DriverAdminPage extends StatefulWidget {
  @override
  _DriverAdminPageState createState() => _DriverAdminPageState();
}

class _DriverAdminPageState extends State<DriverAdminPage> {
  bool tripActive = false;
  String truckNumber = "GJ 05 AB 1234";
  String tripNumber = "T-2025-001";
  late GoogleMapController mapController;
  final LatLng _startPosition = LatLng(21.1702, 72.8311);
  final LatLng _endPosition = LatLng(21.3039, 72.8222);
  Set<Polyline> _polylines = {};
  List<LatLng> _routePoints = [];
  Set<Marker> _markers = {};
  int _currentIndex = 0;
  late BitmapDescriptor customIcon;
  @override
  void initState() {
    super.initState();
    _getRoute();
    _loadCustomMarker()
;  }

  void _toggleTripStatus() {
    setState(() {
      tripActive = !tripActive;
    });
  }
  Future<void> _loadCustomMarker() async {
    customIcon = await BitmapDescriptor.fromAssetImage(
      ImageConfiguration(size: Size(48, 48)),
      'assets/truck.png',
    );

    setState(() {
      _markers.add(Marker(
        markerId: MarkerId("start"),
        position: _startPosition,
        icon: customIcon,
        infoWindow: InfoWindow(title: "Start Point"),
      ));

      _markers.add(Marker(
        markerId: MarkerId("end"),
        position: _endPosition,
        icon: customIcon,
        infoWindow: InfoWindow(title: "End Point"),
      ));
    });
  }
  Future<void> _getRoute() async {
    String url =
        "http://router.project-osrm.org/route/v1/driving/${_startPosition.longitude},${_startPosition.latitude};${_endPosition.longitude},${_endPosition.latitude}?overview=full&geometries=polyline";

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      String polyline = data['routes'][0]['geometry'];
      setState(() {
        _routePoints = _decodePolyline(polyline);
        _polylines.add(Polyline(
          polylineId: PolylineId("route"),
          points: _routePoints,
          color: Color(0xff3d8842),
          width: 5,
        ));
      });
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> polylineCoords = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int shift = 0, result = 0;
      int byte;
      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1F) << shift;
        shift += 5;
      } while (byte >= 0x20);
      int deltaLat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += deltaLat;

      shift = 0;
      result = 0;
      do {
        byte = encoded.codeUnitAt(index++) - 63;
        result |= (byte & 0x1F) << shift;
        shift += 5;
      } while (byte >= 0x20);
      int deltaLng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += deltaLng;

      polylineCoords.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return polylineCoords;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/app_logo.png',
              height: 50,
            ),
            SizedBox(width: 10),
            Text(
              "Smart Waste \nManagement",
              style: GoogleFonts.montserrat(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green[700],
        elevation: 4,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 20),
            Container(
              height: 250,
              margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 3,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _startPosition,
                    zoom: 12.0,
                  ),
                  onMapCreated: (GoogleMapController controller) {
                    mapController = controller;
                    _getRoute();
                  },
                  markers: _markers,
                  polylines: _polylines,
                ),
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(right: 20, left: 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(FontAwesomeIcons.truck, color: Colors.green[900], size: 28),
                      SizedBox(width: 10),
                      Text(
                        "Truck Information",
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  Divider(color: Colors.green[700]),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Truck Number:",
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          )),
                      Text(truckNumber,
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[900],
                          )),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Trip Number:",
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          )),
                      Text(tripNumber,
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[900],
                          )),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Trip Status:",
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          )),
                      Text(
                        tripActive ? "Active" : "Not Started",
                        style: GoogleFonts.montserrat(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: tripActive ? Colors.green[900] : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: tripActive ? Colors.redAccent : Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              ),
              onPressed: _toggleTripStatus,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(tripActive ? Icons.stop : Icons.play_arrow, size: 28),
                  SizedBox(width: 10),
                  Text(
                    tripActive ? "Stop Trip" : "Start Trip",
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: Color(0xffc8e6c9),
        buttonBackgroundColor: Colors.white,
        height: 60,
        items: [
          Icon(FontAwesomeIcons.home, size: 28, color: Colors.green[700]),
          Icon(FontAwesomeIcons.user, size: 28, color: Colors.green[700]),
        ],
        animationCurve: Curves.easeInOut,
        animationDuration: Duration(milliseconds: 400),
        index: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
