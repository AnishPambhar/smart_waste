import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../Provider/complaint_provider.dart';

class ComplaintHistoryPage extends StatefulWidget {
  @override
  _ComplaintHistoryPageState createState() => _ComplaintHistoryPageState();
}

class _ComplaintHistoryPageState extends State<ComplaintHistoryPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<ComplaintProvider>(context, listen: false).fetchComplaints());
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return "Unknown Date";
    if (timestamp is Timestamp) {
      DateTime date = timestamp.toDate();
      return "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
    }
    return "Unknown Date";
  }

  @override
  Widget build(BuildContext context) {
    final complaintProvider = Provider.of<ComplaintProvider>(context);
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
                "My Complaints",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Metropolis',
                ),
              ),
              Text(
                "History & Tracking",
                style: TextStyle(fontSize: 12, color: Colors.white70, letterSpacing: 1),
              ),
            ],
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: RefreshIndicator(
        color: themeColor,
        onRefresh: () => complaintProvider.fetchComplaints(),
        child: complaintProvider.complaintHistory.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20, 25, 20, 30),
                itemCount: complaintProvider.complaintHistory.length,
                itemBuilder: (context, index) {
                  final complaint = complaintProvider.complaintHistory[index];
                  return _buildComplaintCard(complaint, index);
                },
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: FadeInDown(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.green[50],
                shape: BoxShape.circle,
              ),
              child: Icon(FontAwesomeIcons.fileSignature, size: 60, color: Colors.green[200]),
            ),
            SizedBox(height: 20),
            Text(
              "No complaints yet",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[700]),
            ),
            SizedBox(height: 10),
            Text(
              "Your filed complaints will appear here.",
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComplaintCard(Map<String, dynamic> item, int index) {
    bool isResolved = item['done'] ?? false;
    Color statusColor = isResolved ? Colors.green : Colors.orange;

    return FadeInUp(
      delay: Duration(milliseconds: index * 100),
      child: Container(
        margin: EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.grey[50]!, width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: Offset(0, 8)),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isResolved ? Icons.check_circle : Icons.pending,
                              size: 14,
                              color: statusColor,
                            ),
                            SizedBox(width: 6),
                            Text(
                              isResolved ? "RESOLVED" : "PENDING",
                              style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _formatDate(item['timestamp']),
                        style: TextStyle(color: Colors.grey[400], fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(height: 18),
                  Text(
                    item['complaintType'] ?? "General Complaint",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: Colors.red[300]),
                      SizedBox(width: 4),
                      Text("${item['zone']} • ${item['area']}",
                          style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500)),
                    ],
                  ),
                  SizedBox(height: 15),
                  Container(
                    padding: EdgeInsets.all(15),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      item['complaint'] ?? "No details provided.",
                      style: TextStyle(color: Colors.grey[700], fontSize: 13, height: 1.4, fontStyle: FontStyle.italic),
                    ),
                  ),
                  if (item['images'] != null && (item['images'] as List).isNotEmpty) ...[
                    SizedBox(height: 15),
                    SizedBox(
                      height: 60,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: (item['images'] as List).length,
                        itemBuilder: (context, imgIndex) {
                          return Container(
                            margin: EdgeInsets.only(right: 10),
                            width: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              image: DecorationImage(
                                image: NetworkImage(item['images'][imgIndex]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
              ),
              child: Row(
                children: [
                  Text("Ref ID: #${item['id'].toString().substring(0, 8).toUpperCase()}",
                      style: TextStyle(fontSize: 10, color: Colors.grey[400], fontWeight: FontWeight.bold)),
                  Spacer(),
                  GestureDetector(
                    onTap: () {
                      // Logic for details
                    },
                    child: Text("Track Status",
                        style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                  Icon(Icons.chevron_right, color: Color(0xFF2E7D32), size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
