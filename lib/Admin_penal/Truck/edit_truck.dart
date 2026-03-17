import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class TruckManagementPage extends StatefulWidget {
  @override
  _TruckManagementPageState createState() => _TruckManagementPageState();
}

class _TruckManagementPageState extends State<TruckManagementPage> {
  final CollectionReference trucks = FirebaseFirestore.instance.collection('trucks');
  final CollectionReference drivers = FirebaseFirestore.instance.collection('driver');

  Map<String, String> driverNames = {}; // Store driver ID -> Driver Name
  bool isDriversLoaded = false;
  bool isUpdating = false; // Track loading state for updates

  @override
  void initState() {
    super.initState();
    fetchDrivers();
  }

  /// Fetch Driver Names from Firestore
  Future<void> fetchDrivers() async {
    try {
      QuerySnapshot snapshot = await drivers.get();
      Map<String, String> tempMap = {};
      for (var doc in snapshot.docs) {
        tempMap[doc.id] = doc['name'];
      }
      setState(() {
        driverNames = tempMap;
        isDriversLoaded = true;
      });
    } catch (e) {
      print("Error fetching drivers: $e");
    }
  }

  /// Edit Truck Data
  void _editTruck(String id, Map<String, dynamic> truckData) {
    TextEditingController nameController = TextEditingController(text: truckData['truckName']);
    TextEditingController numberController = TextEditingController(text: truckData['truckNumber']);
    TextEditingController routeController = TextEditingController(text: truckData['routeName']);
    TextEditingController timeController = TextEditingController(text: truckData['startTime']);
    String? currentDriverId = truckData['driverId'];
    bool isUpdating = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 10,
              backgroundColor: Color(0xFFC8E6C9), // Theme color
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Edit Truck", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green[900])),
                      SizedBox(height: 12),
                      _buildTextField(nameController, "Truck Name"),
                      _buildTextField(numberController, "Truck Number"),
                      _buildTextField(routeController, "Route Name"),

                      // 🕒 Time Picker Field
                      GestureDetector(
                        onTap: () async {
                          TimeOfDay? pickedTime = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (pickedTime != null) {
                            String formattedTime = pickedTime.format(context);
                            setDialogState(() => timeController.text = formattedTime);
                          }
                        },
                        child: AbsorbPointer(
                          child: _buildTextField(timeController, "Start Time"),
                        ),
                      ),

                      SizedBox(height: 12),

                      // Dropdown
                      DropdownButtonFormField<String>(
                        value: currentDriverId,
                        items: driverNames.entries.map((entry) {
                          return DropdownMenuItem(value: entry.key, child: Text(entry.value));
                        }).toList(),
                        onChanged: (value) => setDialogState(() => currentDriverId = value),
                        decoration: InputDecoration(
                          labelText: "Select Driver",
                          labelStyle: TextStyle(color: Colors.green[800], fontSize: 14, fontWeight: FontWeight.bold),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(color: Colors.green.shade700, width: 1.5),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(color: Colors.green.shade900, width: 2),
                          ),
                          contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                        ),
                        icon: Icon(Icons.arrow_drop_down, color: Colors.green[900]),
                        dropdownColor: Colors.white,
                        style: TextStyle(color: Colors.green[900], fontSize: 16, fontWeight: FontWeight.w500),
                      ),

                      SizedBox(height: 20),

                      // Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text("Cancel", style: TextStyle(color: Colors.green[900], fontWeight: FontWeight.bold)),
                          ),
                          ElevatedButton(
                            onPressed: isUpdating
                                ? null
                                : () {
                              setDialogState(() => isUpdating = true);
                              trucks.doc(id).update({
                                'truckName': nameController.text,
                                'truckNumber': numberController.text,
                                'routeName': routeController.text,
                                'startTime': timeController.text,
                                'driverId': currentDriverId,
                              }).then((_) {
                                setDialogState(() => isUpdating = false);
                                Navigator.pop(context);

                                // 🎉 Show Success Snackbar
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        Icon(Icons.check_circle, color: Colors.white),
                                        SizedBox(width: 10),
                                        Text(
                                          "Truck updated successfully!",
                                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    backgroundColor: Colors.green[700],
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    margin: EdgeInsets.all(16),
                                    duration: Duration(seconds: 3),
                                  ),
                                );
                              }).catchError((error) {
                                setDialogState(() => isUpdating = false);

                                // ❌ Show Error Snackbar
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        Icon(Icons.error, color: Colors.white),
                                        SizedBox(width: 10),
                                        Text(
                                          "Error updating truck!",
                                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    backgroundColor: Colors.red[700],
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    margin: EdgeInsets.all(16),
                                    duration: Duration(seconds: 3),
                                  ),
                                );
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              backgroundColor: Colors.green[800],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              shadowColor: Colors.green[900]!.withOpacity(0.4),
                              elevation: 6,
                            ),
                            child: isUpdating
                                ? SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                            )
                                : Text("Save", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }




  /// Delete Truck Data
  void _deleteTruck(String id) {
    showDialog(
      context: context,
      builder: (context) {
        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Smooth rounded edges
            title: Text(
              "Delete Truck",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.redAccent),
            ),
            content: Text(
              "Are you sure you want to delete this truck?",
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel", style: TextStyle(color: Colors.grey[700], fontSize: 16)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                onPressed: isLoading
                    ? null // Disable button while loading
                    : () async {
                  setState(() => isLoading = true); // Start loading

                  try {
                    await trucks.doc(id).delete();
                    Navigator.pop(context);

                    // 🎉 Show Success Snackbar
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.white),
                            SizedBox(width: 10),
                            Text(
                              "Truck deleted successfully!",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        backgroundColor: Colors.green[700], // Success color
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: EdgeInsets.all(16),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  } catch (e) {
                    setState(() => isLoading = false); // Stop loading on error

                    // ❌ Show Error Snackbar
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.error, color: Colors.white),
                            SizedBox(width: 10),
                            Text(
                              "Error deleting truck: ${e.toString()}",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        backgroundColor: Colors.redAccent,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: EdgeInsets.all(16),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  }
                },
                child: isLoading
                    ? CircularProgressIndicator(color: Colors.white) // Show loading indicator
                    : Text("Delete", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ],
          ),
        );
      },
    );
  }




  /// Build TextField
  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.green.shade900.withOpacity(0.3), // Dark green shadow for depth
              offset: Offset(4, 4),
              blurRadius: 8,
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.6), // Light highlight effect
              offset: Offset(-3, -3),
              blurRadius: 6,
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          style: TextStyle(fontSize: 16, color: Colors.green[900], fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(color: Colors.green[800], fontSize: 14, fontWeight: FontWeight.bold),
            filled: true,
            fillColor: Colors.white, // ✅ Keep background WHITE
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.green.shade700, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.green.shade900, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          ),
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff3d8842),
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
          "Truck Management",
          style: GoogleFonts.montserrat(
            fontSize: 22,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 4,
        shadowColor: Colors.black26,
      ),
      body: isDriversLoaded
          ? StreamBuilder(
        stream: trucks.snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No trucks available"));
          }
          return ListView(
            padding: EdgeInsets.all(10),
            children: snapshot.data!.docs.map((doc) {
              Map<String, dynamic> truckData = doc.data() as Map<String, dynamic>;
              String driverId = truckData['driverId'];
              String driverName = driverNames[driverId] ?? 'No Driver Assigned';
              return Card(
                margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 8,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFA5D6A7), Color(0xFF81C784)], // Light to Dark Green Gradient
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              truckData['truckName'],
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () => _editTruck(doc.id, truckData),
                                  child: CircleAvatar(
                                    backgroundColor: Colors.blueAccent.shade700,
                                    radius: 18,
                                    child: Icon(Icons.edit_square, color: Colors.white, size: 20),
                                  ),
                                ),
                                SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => _deleteTruck(doc.id),
                                  child: CircleAvatar(
                                    backgroundColor: Colors.redAccent.shade700,
                                    radius: 18,
                                    child: Icon(Icons.delete_forever, color: Colors.white, size: 20),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 6),
                        Divider(color: Colors.white.withOpacity(0.8), thickness: 1),
                        SizedBox(height: 10),
                        _buildDetailRow(Icons.directions_bus, "Truck Number: ${truckData['truckNumber']}"),
                        _buildDetailRow(Icons.map, "Route: ${truckData['routeName']}"),
                        _buildDetailRow(Icons.access_time, "Start Time: ${truckData['startTime']}"),
                        _buildDetailRow(Icons.person, "Driver: $driverName"),
                      ],
                    ),
                  ),
                ),
              );

            }).toList(),
          );
        },
      )
          : Center(child: CircularProgressIndicator()),
    );
  }
  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: Color(0xFF3D8842), size: 20),
          SizedBox(width: 8),
          Text(text, style: TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }
}
