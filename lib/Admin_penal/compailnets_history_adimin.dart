import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:smart_waste/Provider/complaint_provider.dart';

class ManageComplaintsHistory extends StatefulWidget {
  @override
  _ManageComplaintsHistoryState createState() => _ManageComplaintsHistoryState();
}

class _ManageComplaintsHistoryState extends State<ManageComplaintsHistory> {
  bool isLoading = false; // Loading state

  @override
  void initState() {
    super.initState();
    Provider.of<ComplaintProvider>(context, listen: false).fetchComplaints();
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
  String searchQuery = '';
  bool isSearching = false;

  @override
  Widget build(BuildContext context) {
    final complaintProvider = Provider.of<ComplaintProvider>(context);
    final resolvedComplaints = complaintProvider.complaintHistory
        .where((item) =>
    item['done'] == true &&
        item['id'].toString().contains(searchQuery)) // 🔍 Search by Complaint ID
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF3D8842),
        elevation: 0,
        leading: isSearching
            ? IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            setState(() {
              isSearching = false;
              searchQuery = '';
            });
          },
        )
            : GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
            ),
            child: Center(child: Icon(Icons.arrow_back, color: Color(0xFF3D8842), size: 26)),
          ),
        ),
        title: isSearching
            ? TextField(
          autofocus: true,
          keyboardType: TextInputType.number, // 💡 Ensures numeric input
          style: TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Search by Complaint ID...",
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
          onChanged: (value) {
            setState(() => searchQuery = value);
          },
        )
            : Text(
          "Manage Complaints",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white, fontFamily: 'Metropolis'),
        ),
        actions: [
          if (!isSearching)
            IconButton(
              icon: Icon(Icons.search, color: Colors.white),
              onPressed: () {
                setState(() => isSearching = true);
              },
            ),
        ],
        centerTitle: true,
      ),
      body: resolvedComplaints.isEmpty
          ? Center(child: Text("No complaints available", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))
          : ListView.builder(
        padding: EdgeInsets.all(10),
        itemCount: resolvedComplaints.length,
        itemBuilder: (context, index) {
          final item = resolvedComplaints[index];
          return Card(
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
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          SizedBox(width: 6),
                          Text(
                            'Resolved',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                    ),
                  ),

                ],
              ),
            ),
          );
        },
      ),
    );
  }
}