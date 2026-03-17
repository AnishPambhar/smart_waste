import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'fullsacreen_map.dart';

class DustbinTruckTrackingPage extends StatefulWidget {
  @override
  _DustbinTruckTrackingPageState createState() => _DustbinTruckTrackingPageState();
}

class _DustbinTruckTrackingPageState extends State<DustbinTruckTrackingPage> {
  late GoogleMapController _mapController;
  LatLng _userPosition = LatLng(21.1802, 72.8155); // Dr. S & SS Gandhi College, Surat
  Set<Marker> _markers = {};
  Location _location = Location();
  late BitmapDescriptor _truckIcon;

  @override
  void initState() {
    super.initState();
    _setCustomMarker();
    _getUserLocation();
  }

  Future<void> _setCustomMarker() async {
    _truckIcon = await BitmapDescriptor.fromAssetImage(
      ImageConfiguration(size: Size(32, 32)),
      'assets/truck.png',
    );
    _loadDummyTrucks();
  }

  Future<void> _getUserLocation() async {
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
      _userPosition = LatLng(locationData.latitude!, locationData.longitude!);
      _markers.add(
        Marker(
          markerId: MarkerId("user"),
          position: _userPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(title: "My Location"),
        ),
      );
    });
  }

  void _loadDummyTrucks() {
    setState(() {
      _markers.addAll({
        Marker(
          markerId: MarkerId("truck1"),
          position: LatLng(21.1830, 72.8180), // Nearby Majura Gate
          icon: _truckIcon,
          infoWindow: InfoWindow(title: "Truck - SMC 4022"),
        ),
        Marker(
          markerId: MarkerId("truck2"),
          position: LatLng(21.1780, 72.8120), // Towards Ring Road
          icon: _truckIcon,
          infoWindow: InfoWindow(title: "Truck - SMC 1288"),
        ),
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.green[700]!;

    return Scaffold(
      backgroundColor: Color(0xFFF9FBF9),
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: themeColor,
        elevation: 0,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: IconButton(
            icon: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          "Live Truck Tracking",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'Metropolis',
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Column(
          children: [
            // **Live Map Card**
            FadeInDown(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FullScreenMapPage(
                        currentPosition: _userPosition,
                        truckMarkers: _markers,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: EdgeInsets.fromLTRB(20, 20, 20, 10),
                  height: 240,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 8)),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: Stack(
                      children: [
                        GoogleMap(
                          initialCameraPosition: CameraPosition(target: _userPosition, zoom: 13),
                          markers: _markers,
                          myLocationEnabled: true,
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: false,
                          onMapCreated: (controller) => _mapController = controller,
                        ),
                        Positioned(
                          bottom: 15,
                          right: 15,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.fullscreen, color: themeColor, size: 18),
                                SizedBox(width: 4),
                                Text("Full View", style: TextStyle(color: themeColor, fontWeight: FontWeight.bold, fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // **Nearby Trucks List**
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Active Trucks",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.green[100], borderRadius: BorderRadius.circular(6)),
                    child: Text("3 Online", style: TextStyle(color: themeColor, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),

            ListView(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildModernTruckCard("Adajan Waste Mgmt", "GJ-05-SR-1234", "Ramesh Bhai", "2.4 km away", true),
                _buildModernTruckCard("Varachha Cleaners", "GJ-05-VC-5678", "Suresh Kumar", "4.1 km away", false),
                _buildModernTruckCard("Surat Waste Mgmt", "GJ-05-SW-9012", "Mahesh Yadav", "5.8 km away", true),
              ],
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildModernTruckCard(String company, String id, String driver, String distance, bool isActive) {
    final themeColor = Colors.green[700]!;

    return FadeInUp(
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.green[50]!, width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(FontAwesomeIcons.truckFast, color: themeColor, size: 24),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(id, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
                      SizedBox(width: 8),
                      if (isActive)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: Colors.greenAccent[400], shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  Text(company, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.person_outline, size: 14, color: Colors.grey),
                      SizedBox(width: 4),
                      Text(driver, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      SizedBox(width: 15),
                      Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                      SizedBox(width: 4),
                      Text(distance, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.keyboard_arrow_right, color: Colors.grey[300]),
          ],
        ),
      ),
    );
  }
}