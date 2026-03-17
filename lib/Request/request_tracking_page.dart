import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:smart_waste/Request/request_status.dart';

class TruckRequestsPage extends StatefulWidget {
  @override
  _TruckRequestsPageState createState() => _TruckRequestsPageState();
}

class _TruckRequestsPageState extends State<TruckRequestsPage> {
  List<Map<String, dynamic>> requests = [
    {
      "id": "SMC-7721",
      "truckType": "Small Truck",
      "image": "assets/small_truck.png",
      "status": "On the Way",
      "driverName": "Rajesh Bhai",
      "destination": "Piplod, Surat",
      "eta": "12 mins",
      "time": "Today, 04:30 PM"
    },
    {
      "id": "SMC-8834",
      "truckType": "Medium Truck",
      "image": "assets/medium_truck.png",
      "status": "Processing",
      "driverName": "Suresh Patel",
      "destination": "Varachha, Surat",
      "eta": "Calculating...",
      "time": "Today, 05:15 PM"
    },
    {
      "id": "SMC-1209",
      "truckType": "Large Truck",
      "image": "assets/large_truck.png",
      "status": "Delivered",
      "driverName": "Mahesh Yadav",
      "destination": "Adajan, Surat",
      "eta": "Arrived",
      "time": "Yesterday, 10:00 AM"
    },
  ];

  @override
  Widget build(BuildContext context) {
    final themeColor = Color(0xFF2E7D32);

    return Scaffold(
      backgroundColor: Color(0xFFF9FBF9),
      appBar: AppBar(
        toolbarHeight: 90,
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
                "Truck Requests",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Metropolis',
                ),
              ),
              Text(
                "Track your collection status",
                style: TextStyle(fontSize: 12, color: Colors.white70, letterSpacing: 1),
              ),
            ],
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, 25, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("Active Requests"),
            SizedBox(height: 15),
            ..._buildRequestCards(isCompleted: false),
            
            SizedBox(height: 30),
            _buildSectionTitle("Recently Completed"),
            SizedBox(height: 15),
            ..._buildRequestCards(isCompleted: true),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return FadeInLeft(
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: Color(0xFF2E7D32),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'Metropolis'),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRequestCards({required bool isCompleted}) {
    List<Map<String, dynamic>> filteredList = requests
        .where((req) => isCompleted ? req["status"] == "Delivered" : req["status"] != "Delivered")
        .toList();

    return List.generate(filteredList.length, (index) {
      final req = filteredList[index];
      return FadeInUp(
        delay: Duration(milliseconds: index * 100),
        child: _buildTrackingCard(req, isCompleted),
      );
    });
  }

  Widget _buildTrackingCard(Map<String, dynamic> req, bool isCompleted) {
    Color statusColor = _getStatusColor(req["status"]);

    return Container(
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: Offset(0, 8)),
        ],
        border: Border.all(color: Colors.grey[50]!, width: 1.5),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Truck Image Container
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Image.asset(req["image"], width: 50, height: 50),
                ),
                SizedBox(width: 15),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            req["truckType"],
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                          ),
                          Text(
                            req["id"],
                            style: TextStyle(fontSize: 10, color: Colors.grey[400], fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(FontAwesomeIcons.circleUser, size: 10, color: Colors.grey[400]),
                          SizedBox(width: 6),
                          Text(req["driverName"], style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 12, color: Colors.red[300]),
                          SizedBox(width: 4),
                          Text(req["destination"], style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                        ],
                      ),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          req["status"].toString().toUpperCase(),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Footer
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time, size: 14, color: Colors.grey[400]),
                SizedBox(width: 6),
                Text(req["time"], style: TextStyle(fontSize: 11, color: Colors.grey[500], fontWeight: FontWeight.w500)),
                Spacer(),
                if (!isCompleted)
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TruckOrderStatusPage(
                            orderStatus: req["status"],
                          ),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Text("Track Status",
                            style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold, fontSize: 13)),
                        Icon(Icons.chevron_right, color: Color(0xFF2E7D32), size: 18),
                      ],
                    ),
                  ),
                if (isCompleted)
                  Text("Completion Summary",
                      style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.bold, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Processing":
        return Colors.orange;
      case "On the Way":
        return Colors.blue;
      case "Delivered":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
