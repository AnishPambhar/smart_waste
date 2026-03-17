import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smart_waste/Provider/complaint_provider.dart';

class ManageComplaintsPage extends StatefulWidget {
  @override
  _ManageComplaintsPageState createState() => _ManageComplaintsPageState();
}

class _ManageComplaintsPageState extends State<ManageComplaintsPage> {
  bool isLoading = false; // Loading state

  @override
  void initState() {
    super.initState();
    Provider.of<ComplaintProvider>(context, listen: false).fetchComplaints();
  }

  /// ✅ Show Confirmation Dialog
  void showConfirmationDialog(BuildContext context, String complaintId) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: "Confirm",
      transitionDuration: Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween(begin: 0.85, end: 1.0).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                ),
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 24),
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 50),
                      SizedBox(height: 10),
                      Text(
                        "Confirm Resolution",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Are you sure you want to mark this complaint as resolved?",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                      SizedBox(height: 20),
                      Divider(height: 1, color: Colors.black12),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: Text("Cancel", style: TextStyle(fontSize: 16)),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                markComplaintResolved(complaintId);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 12),
                                elevation: 4,
                              ),
                              child: Text("Yes", style: TextStyle(fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }




  /// ✅ Mark Complaint as Resolved with Smooth Loading
  void markComplaintResolved(String complaintId) async {
    setState(() => isLoading = true);

    await Future.delayed(Duration(seconds: 3)); // Fake Loading Time
    await Provider.of<ComplaintProvider>(context, listen: false)
        .updateComplaintStatus(complaintId, true);

    setState(() => isLoading = false);
  }
  void showImagePopup(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              /// ✅ Full-Screen Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black.withOpacity(0.5),
                      child: Center(child: CircularProgressIndicator(color: Colors.white)),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Icon(Icons.broken_image, size: 100, color: Colors.grey),
                  ),
                ),
              ),

              /// ✅ Close Button
              Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                  icon: Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    final complaintProvider = Provider.of<ComplaintProvider>(context);

    return Scaffold(
      backgroundColor: Color(0xFFF1F8E9),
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
          "Manage Complaints",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
            fontFamily: 'Metropolis',
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          complaintProvider.complaintHistory.where((item) => item['done'] == false).isEmpty
              ? Center(child: Text("No pending complaints", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))
              : ListView.builder(
            padding: EdgeInsets.all(10),
            itemCount: complaintProvider.complaintHistory.where((item) => item['done'] == false).length,
            itemBuilder: (context, index) {
              final pendingComplaints = complaintProvider.complaintHistory.where((item) => item['done'] == false).toList();
              final item = pendingComplaints[index];

              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(2, 3),
                    ),
                  ],
                ),
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  elevation: 6,
                  shadowColor: Colors.black26,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// ✅ Complaint ID (Styled as a Tag)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Complaint ID: ${item['id']}',
                            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.blueGrey),
                          ),
                        ),
                        SizedBox(height: 10),

                        /// ✅ Citizen Name & Contact
                        Row(
                          children: [
                            Icon(Icons.person, color: Colors.blueGrey, size: 20),
                            SizedBox(width: 6),
                            Text(
                              '${item['name']}',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Icon(Icons.phone, color: Colors.green, size: 18),
                            SizedBox(width: 6),
                            Text(
                              '${item['contact']}',
                              style: TextStyle(color: Colors.black87, fontSize: 14),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.redAccent, size: 18),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${item['address']}',
                                style: TextStyle(color: Colors.black54, fontSize: 14),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        Divider(),

                        /// ✅ Zone & Area
                        Row(
                          children: [
                            Icon(Icons.map, color: Colors.deepPurple, size: 20),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${item['zone']} - ${item['area']}',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),

                        /// ✅ Complaint Details
                        Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Complaint Type: ${item['complaintType']}',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '${item['complaint']}',
                                style: TextStyle(fontSize: 14, color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 10),

                        /// ✅ Complaint Images (Smooth Scrolling)
                        if (item['images'] != null && item['images'].isNotEmpty)
                          SizedBox(
                            height: 120,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: item['images'].length,
                              itemBuilder: (context, index) {
                                return GestureDetector(
                                  onTap: () => showImagePopup(context, item['images'][index]),
                                  child: Padding(
                                    padding: EdgeInsets.only(right: 8),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        item['images'][index],
                                        width: 120,
                                        height: 120,
                                        fit: BoxFit.cover,
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) return child;
                                          return Container(
                                            width: 120,
                                            height: 120,
                                            color: Colors.grey[300],
                                            child: Center(child: CircularProgressIndicator()),
                                          );
                                        },
                                        errorBuilder: (context, error, stackTrace) => Container(
                                          width: 120,
                                          height: 120,
                                          color: Colors.grey[300],
                                          child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                        /// ✅ Mark as Resolved Button
                        SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () {
                              showConfirmationDialog(context, item['id']);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: Text(
                              'Mark as Resolved',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          /// ✅ Smooth Loading Overlay with Animation
          if (isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black54.withOpacity(0.6),
                child: Center(
                  child: TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: Duration(milliseconds: 700),
                    builder: (context, double scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                spreadRadius: 2,
                              )
                            ],
                          ),
                          child: Lottie.asset(
                            'assets/Loading.json',
                            width: 100,
                            height: 100,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),


    );
  }
}
