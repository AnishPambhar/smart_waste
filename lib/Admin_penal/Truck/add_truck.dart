import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

class AddTruckPage extends StatefulWidget {
  @override
  _AddTruckPageState createState() => _AddTruckPageState();
}

class _AddTruckPageState extends State<AddTruckPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController truckNameController = TextEditingController();
  TextEditingController truckNumberController = TextEditingController();
  TextEditingController driverNameController = TextEditingController();
  TextEditingController routeNameController = TextEditingController();
  TextEditingController startTimeController = TextEditingController();
  String? selectedDriverId;
  bool isLoading = false;
  Future<List<QueryDocumentSnapshot>> fetchDrivers() async {
    var snapshot = await FirebaseFirestore.instance.collection('driver').get();
    return snapshot.docs;
  }
  Future<void> addTruckToFirebase() async {
    if (selectedDriverId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select a driver")),
      );
      return;
    }
    setState(() {
      isLoading = true;
    });

    try {
      String truckId = FirebaseFirestore.instance.collection('trucks').doc().id;
      await FirebaseFirestore.instance.collection('trucks').doc(truckId).set({
        'truckId': truckId,
        'driverId': selectedDriverId,
        'truckName': truckNameController.text.trim(),
        'truckNumber': truckNumberController.text.trim(),
        'routeName': routeNameController.text.trim(),
        'startTime': startTimeController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      await Future.delayed(Duration(seconds: 3)); // Wait for 3 seconds before showing success
      showSuccessDialog();
    } catch (e) {
      await Future.delayed(Duration(seconds: 3)); // Wait for 3 seconds before showing error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Error: ${e.toString()}",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          elevation: 6.0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: Duration(seconds: 3),
          action: SnackBarAction(
            label: "Retry",
            textColor: Colors.white,
            onPressed: () {
              addTruckToFirebase(); // Retry the action
            },
          ),
        ),
      );

    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 5,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  FontAwesomeIcons.exclamationTriangle,
                  size: 50,
                  color: Colors.amber[700],
                ),
                SizedBox(height: 15),
                Text(
                  "Confirm Action",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Are you sure you want to add this truck?",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          textStyle: TextStyle(fontSize: 16),
                        ),
                        child: Text("Cancel"),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          addTruckToFirebase();
                        },
                        child: Text(
                          "Confirm",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevents accidental dismiss
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 5,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  builder: (context, double value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Icon(
                        FontAwesomeIcons.checkCircle,
                        size: 60,
                        color: Colors.green[700],
                      ),
                    );
                  },
                ),
                SizedBox(height: 15),
                Text(
                  "Success!",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Truck has been added successfully.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
                SizedBox(height: 25),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: Text(
                    "OK",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
          "Add New Truck",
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
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildTextField("Truck Name", truckNameController, FontAwesomeIcons.truck),
                    buildTextField("Truck Number", truckNumberController, FontAwesomeIcons.hashtag),
                    FutureBuilder(
                      future: fetchDrivers(),
                      builder: (context, AsyncSnapshot<List<QueryDocumentSnapshot>> snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Container(
                            height: 55,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          );
                        }

                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return Text("No drivers found", style: TextStyle(color: Colors.red));
                        }

                        List<DropdownMenuItem<String>> driverItems = snapshot.data!
                            .map((doc) => DropdownMenuItem(
                          value: doc.id,
                          child: Text(
                            doc['name'],
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black),
                          ),
                        ))
                            .toList();

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: DropdownButtonFormField<String>(
                            value: selectedDriverId,
                            items: driverItems,
                            onChanged: (value) {
                              setState(() {
                                selectedDriverId = value;
                              });
                            },
                            decoration: InputDecoration(
                              labelText: "Select Driver",
                              prefixIcon: Icon(FontAwesomeIcons.user, color: Colors.green[700]), // Matching icon
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey[400]!, width: 1.5),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.green[700]!, width: 2),
                              ),
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                            icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey[600], size: 28),
                            dropdownColor: Colors.white, // Matches TextField background
                            style: TextStyle(color: Colors.black, fontSize: 16),
                          ),
                        );
                      },
                    ),

                    buildTextField("Route Name", routeNameController, FontAwesomeIcons.route),
                    buildTextField("Start Time", startTimeController, FontAwesomeIcons.clock, isTime: true),
                    SizedBox(height: 20),
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            showConfirmationDialog();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          backgroundColor: Colors.green[700],
                        ),
                        child: Text(
                          "Add Truck",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
          if (isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black54.withOpacity(0.6), // Smooth semi-transparent overlay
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
                            'assets/Loading.json', // Use a cool loading animation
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

  Widget buildTextField(String label, TextEditingController controller, IconData icon, {bool isTime = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.green[700]),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        readOnly: isTime,
        validator: (value) => value!.isEmpty ? "$label is required" : null,
        onTap: isTime
            ? () async {
          TimeOfDay? pickedTime = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.now(),
          );
          if (pickedTime != null) {
            setState(() {
              controller.text = pickedTime.format(context);
            });
          }
        }
            : null,
      ),
    );
  }
}