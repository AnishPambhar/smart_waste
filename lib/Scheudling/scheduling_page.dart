import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:smart_waste/tracking/fullsacreen_map.dart';

class TruckSchedulingPage extends StatefulWidget {
  @override
  _TruckSchedulingPageState createState() => _TruckSchedulingPageState();
}

class _TruckSchedulingPageState extends State<TruckSchedulingPage> {
  String selectedZone = 'Varachha Zone';
  late GoogleMapController _mapController;
  Location _location = Location();
  LatLng _userPosition = LatLng(21.1802, 72.8155); // Surat Default

  final Map<String, List<Map<String, String>>> zoneWiseTrucks = {
    'Varachha Zone': [
      {'truck': 'GJ-05-TR-101', 'time': '08:00 AM', 'driver': 'Rajesh Kumar', 'type': 'Compactor', 'capacity': '8 Ton', 'status': 'En Route', 'area': 'Mini Bazar'},
      {'truck': 'GJ-05-TR-102', 'time': '10:30 AM', 'driver': 'Sanjeev Dev', 'type': 'Dumper', 'capacity': '5 Ton', 'status': 'Scheduled', 'area': 'Kamrej'},
      {'truck': 'GJ-05-TR-105', 'time': '01:15 PM', 'driver': 'Vijay Patel', 'type': 'Compactor', 'capacity': '8 Ton', 'status': 'Scheduled', 'area': 'Mota Varachha'},
      {'truck': 'GJ-05-TR-108', 'time': '04:00 PM', 'driver': 'Rahul Giri', 'type': 'Small Van', 'capacity': '1 Ton', 'status': 'Scheduled', 'area': 'Sarthana'},
    ],
    'Adajan Zone': [
      {'truck': 'GJ-05-TR-202', 'time': '09:00 AM', 'driver': 'Amit Shah', 'type': 'Compactor', 'capacity': '8 Ton', 'status': 'Delayed', 'area': 'Honey Park'},
      {'truck': 'GJ-05-TR-203', 'time': '01:00 PM', 'driver': 'Vijay M.', 'type': 'Dumper', 'capacity': '5 Ton', 'status': 'Scheduled', 'area': 'L.P. Savani'},
      {'truck': 'GJ-05-TR-207', 'time': '03:30 PM', 'driver': 'Kishore J.', 'type': 'Compactor', 'capacity': '8 Ton', 'status': 'Scheduled', 'area': 'Pal'},
    ],
    'Katargam Zone': [
      {'truck': 'GJ-05-TR-303', 'time': '11:00 AM', 'driver': 'Suresh P.', 'type': 'Compactor', 'capacity': '8 Ton', 'status': 'En Route', 'area': 'Gajera Circle'},
      {'truck': 'GJ-05-TR-305', 'time': '02:00 PM', 'driver': 'Manoj V.', 'type': 'Small Van', 'capacity': '1.5 Ton', 'status': 'Scheduled', 'area': 'Laxmi Nagar'},
      {'truck': 'GJ-05-TR-309', 'time': '05:30 PM', 'driver': 'Hiren B.', 'type': 'Dumper', 'capacity': '5 Ton', 'status': 'Scheduled', 'area': 'Causeway Rd'},
    ],
    'Udhna Zone': [
      {'truck': 'GJ-05-TR-404', 'time': '02:30 PM', 'driver': 'Mohit G.', 'type': 'Dumper', 'capacity': '5 Ton', 'status': 'Scheduled', 'area': 'Bhestan'},
      {'truck': 'GJ-05-TR-408', 'time': '05:00 PM', 'driver': 'Sanjay K.', 'type': 'Compactor', 'capacity': '8 Ton', 'status': 'Scheduled', 'area': 'Pandesara'},
    ],
    'Vesu Zone': [
      {'truck': 'GJ-05-TR-505', 'time': '04:00 PM', 'driver': 'Kishan L.', 'type': 'Compactor', 'capacity': '10 Ton', 'status': 'On Time', 'area': 'VIP Road'},
      {'truck': 'GJ-05-TR-508', 'time': '06:30 PM', 'driver': 'Arjun S.', 'type': 'Small Van', 'capacity': '1 Ton', 'status': 'Scheduled', 'area': 'University Road'},
    ],
  };

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    try {
      LocationData? locationData = await _location.getLocation();
      setState(() {
        _userPosition = LatLng(locationData.latitude!, locationData.longitude!);
      });
    } catch (e) {
      print("Error getting location: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.green[700]!;

    return Scaffold(
      backgroundColor: Color(0xFFF4F7F4),
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: themeColor,
        elevation: 0,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10, top: 10),
          child: IconButton(
            icon: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Service Schedule",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Metropolis',
                ),
              ),
              Text(
                "Surat Municipal Corporation",
                style: TextStyle(fontSize: 12, color: Colors.white70, letterSpacing: 1),
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20, top: 10),
            child: Icon(Icons.calendar_month_outlined, color: Colors.white),
          )
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // **Date Section**
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 25, 24, 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Today's Schedule", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                    Text("Thursday, 12 March 2026", style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)]),
                  child: Row(
                    children: [
                      Icon(Icons.tune, size: 16, color: themeColor),
                      SizedBox(width: 4),
                      Text("Filter", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: themeColor)),
                    ],
                  ),
                )
              ],
            ),
          ),

          // **Zone Selector Chips**
          FadeInRight(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              child: Row(
                children: zoneWiseTrucks.keys.map((zone) {
                  bool isSelected = selectedZone == zone;
                  return GestureDetector(
                    onTap: () => setState(() => selectedZone = zone),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      margin: EdgeInsets.only(right: 12),
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? themeColor : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          if (isSelected) BoxShadow(color: themeColor.withOpacity(0.3), blurRadius: 10, offset: Offset(0, 4)),
                          if (!isSelected) BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5, offset: Offset(0, 2)),
                        ],
                      ),
                      child: Text(
                        zone,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[700],
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          SizedBox(height: 15),

          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: Offset(0, -5))],
              ),
              child: ListView.builder(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(24, 30, 24, 20),
                itemCount: zoneWiseTrucks[selectedZone]!.length,
                itemBuilder: (context, index) {
                  return _buildScheduleCard(zoneWiseTrucks[selectedZone]![index], index);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(Map<String, String> truck, int index) {
    final themeColor = Colors.green[700]!;
    final status = truck['status'] ?? 'Scheduled';
    final time = truck['time'] ?? '00:00 AM';
    final timeParts = time.split(' ');
    final timeValue = timeParts.isNotEmpty ? timeParts[0] : '00:00';
    final timeAmPm = timeParts.length > 1 ? timeParts[1] : 'AM';

    Color statusColor;
    switch (status) {
      case 'En Route': statusColor = Colors.blue; break;
      case 'Delayed': statusColor = Colors.orange; break;
      case 'On Time': statusColor = Colors.green; break;
      default: statusColor = Colors.grey;
    }

    return FadeInUp(
      delay: Duration(milliseconds: index * 100),
      child: Container(
        margin: EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.grey[100]!, width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 8)),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // **Time Bubble**
                  Container(
                    width: 70,
                    padding: EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: themeColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        Text(
                          timeValue,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: themeColor),
                        ),
                        Text(
                          timeAmPm,
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: themeColor.withOpacity(0.6)),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 16),
                  
                  // **Truck Details**
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              truck['truck'] ?? 'Unknown',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                            ),
                            Spacer(),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          "${truck['type'] ?? 'Truck'} • ${truck['capacity'] ?? 'N/A'}",
                          style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 14, color: Colors.red[300]),
                            SizedBox(width: 4),
                            Text(truck['area'] ?? 'Surat', style: TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600)),
                            SizedBox(width: 15),
                            Icon(Icons.person, size: 14, color: Colors.blue[300]),
                            SizedBox(width: 4),
                            Text(truck['driver'] ?? 'SMC Driver', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // **Bottom Action Bar**
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
              ),
              child: Row(
                children: [
                  Text("Estimated arrival in 15 mins", style: TextStyle(fontSize: 11, color: Colors.grey[600], fontStyle: FontStyle.italic)),
                  Spacer(),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FullScreenMapPage(
                            currentPosition: _userPosition,
                            truckMarkers: {}, 
                            truckDetails: truck,
                          ),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Text("Track Live", style: TextStyle(color: themeColor, fontWeight: FontWeight.bold, fontSize: 12)),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_right_alt, color: themeColor, size: 18),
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
