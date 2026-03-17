import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'dart:io';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:permission_handler/permission_handler.dart';
import 'package:smart_waste/screens/home_page.dart';

class ComplaintBoxPage extends StatefulWidget {
  @override
  _ComplaintBoxPageState createState() => _ComplaintBoxPageState();
}

class _ComplaintBoxPageState extends State<ComplaintBoxPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController issueController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  File? _image;
  String? selectedZone;
  String? selectedArea;
  String? selectedComplaintType;
  bool isLoading = false;

  final List<String> zones = [
    'Varachha Zone',
    'Adajan Zone',
    'Katargam Zone',
    'Udhna Zone',
    'Vesu Zone'
  ];
  final List<String> areas = [
    'Mini Bazar', 'Kamrej', 'Mota Varachha',
    'Honey Park', 'L.P. Savani', 'Pal',
    'Gajera Circle', 'Laxmi Nagar', 'Causeway Rd',
    'VIP Road', 'University Road'
  ];
  final List<String> complaintTypes = [
    'Garbage Overflow',
    'Collection Delay',
    'Dustbin Broken',
    'Missed Collection',
    'Improper Disposal',
    'Other'
  ];


  List<File> _images = [];

  Future<void> _pickImage(ImageSource source, int? replaceIndex) async {
    final picker = ImagePicker();

    // Request permissions
    if (source == ImageSource.camera) {
      var status = await Permission.camera.request();
      if (status != PermissionStatus.granted) return;
    } else {
      var status = await Permission.storage.request();
      if (status != PermissionStatus.granted) return;
    }

    // Pick image
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        if (replaceIndex != null) {
          _images[replaceIndex] = File(pickedFile.path); // Replace image
        } else if (_images.length < 2) {
          _images.add(File(pickedFile.path)); // Add new image
        }
      });
    }
  }

  void _showImagePickerDialog(int? replaceIndex) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent, // Transparent to allow custom styling
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Color(0xFFC8E6C9), // Light green background
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt, color: Colors.black87),
                title: Text(
                  'Camera',
                  style: TextStyle(
                    fontFamily: 'Metropolis',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera, replaceIndex);
                },
              ),
              Divider(height: 1, color: Colors.black54), // Light divider
              ListTile(
                leading: Icon(Icons.image, color: Colors.black87),
                title: Text(
                  'Gallery',
                  style: TextStyle(
                    fontFamily: 'Metropolis',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery, replaceIndex);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showImageOptionsDialog(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16), // Smooth rounded corners
          ),
          backgroundColor: Color(0xFFC8E6C9), // Light green background
          title: Text(
            "Image Options",
            style: TextStyle(
              fontFamily: 'Metropolis',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          content: Text(
            "Do you want to delete or replace this image?",
            style: TextStyle(
              fontFamily: 'Metropolis',
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
                textStyle: TextStyle(
                  fontFamily: 'Metropolis',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onPressed: () {
                setState(() {
                  _images.removeAt(index); // Delete image
                });
                Navigator.pop(context);
              },
              child: Text("Delete"),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.black87,
                textStyle: TextStyle(
                  fontFamily: 'Metropolis',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                _showImagePickerDialog(index); // Replace image
              },
              child: Text("Replace"),
            ),
          ],
        );
      },
    );
  }


  Widget buildImagePicker() {
    return Row(
      children: [
        for (int i = 0; i < _images.length; i++)
          GestureDetector(
            onTap: () => _showImageOptionsDialog(i),
            child: Container(
              width: 100,
              height: 100,
              margin: EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(_images[i], fit: BoxFit.cover),
              ),
            ),
          ),
        if (_images.length < 2) // Show + icon if less than 2 images
          GestureDetector(
            onTap: () => _showImagePickerDialog(null),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Color(0xFFC8E6C9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Icon(Icons.add, size: 40, color: Colors.grey),
            ),
          ),
      ],
    );
  }

  Future<Future<Object?>> _showConfirmationDialog() async {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Column(
              children: [
                Icon(Icons.warning_amber_rounded, size: 50, color: Colors.orange),
                SizedBox(height: 10),
                Text(
                  "Confirm Submission",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
              ],
            ),
            content: Text(
              "Are you sure you want to submit this complaint?",
              textAlign: TextAlign.center,
            ),
            actionsAlignment: MainAxisAlignment.spaceEvenly,
            actions: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.cancel, color: Colors.black),
                label: Text("Cancel"),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _submitComplaint();
                },
                icon: Icon(Icons.check_circle, color: Colors.white),
                label: Text("Submit"),
              ),
            ],
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        );
      },
    );
  }

  void _submitComplaint() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      try {

        String profId = FirebaseFirestore.instance
            .collection('complaints')
            .doc()
            .id;

        List<String> imageUrls = await _uploadImages();

        await FirebaseFirestore.instance
            .collection('complaints')
            .doc(profId)
            .set({
          'profId': profId,
          'zone': selectedZone,
          'area': selectedArea,
          'complaintType': selectedComplaintType,
          'issue': issueController.text,
          'name': nameController.text,
          'done': false,
          'contact': contactController.text,
          'address': addressController.text,
          'timestamp': Timestamp.now(),
          'images': imageUrls,
        });

        setState(() {
          isLoading = false;
        });

        print("Complaint submitted successfully");

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Complaint submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
              (route) => false,
        );

      } catch (e, stackTrace) {

        print("Complaint Submit Error: $e");
        print("Stack Trace: $stackTrace");

        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }


  Future<List<String>> _uploadImages() async {
    List<String> imageUrls = [];

    for (var image in _images) {
      String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference storageRef = FirebaseStorage.instance.ref().child('complaint_images/$fileName');

      UploadTask uploadTask = storageRef.putFile(image);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      imageUrls.add(downloadUrl);
    }

    return imageUrls;
  }


  @override
  Widget build(BuildContext context) {
    final themeColor = Color(0xFF2E7D32);
    final accentColor = Color(0xFF4CAF50);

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
                "Raise Complaint",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Metropolis',
                ),
              ),
              Text(
                "Quick Response System",
                style: TextStyle(fontSize: 12, color: Colors.white70, letterSpacing: 1),
              ),
            ],
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 25, 20, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    FadeInDown(
                      duration: Duration(milliseconds: 600),
                      child: _buildGlassCard(
                        'Issue Details',
                        FontAwesomeIcons.circleExclamation,
                        [
                          _buildModernDropdown('Select Zone', zones, selectedZone, (value) {
                            setState(() => selectedZone = value);
                          }),
                          SizedBox(height: 16),
                          _buildModernDropdown('Select Area', areas, selectedArea, (value) {
                            setState(() => selectedArea = value);
                          }),
                          SizedBox(height: 16),
                          _buildModernDropdown('Complaint Type', complaintTypes, selectedComplaintType, (value) {
                            setState(() => selectedComplaintType = value);
                          }),
                          SizedBox(height: 16),
                          _buildModernTextField(issueController, 'Describe the issue...', 4, icon: Icons.description_outlined),
                          SizedBox(height: 20),
                          Text("Attach Evidence (Max 2)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[700])),
                          SizedBox(height: 12),
                          buildImagePicker(),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                    FadeInDown(
                      duration: Duration(milliseconds: 600),
                      delay: Duration(milliseconds: 200),
                      child: _buildGlassCard(
                        'Contact Information',
                        FontAwesomeIcons.solidUser,
                        [
                          _buildModernTextField(nameController, 'Full Name', 1, icon: Icons.person_outline),
                          SizedBox(height: 16),
                          _buildModernTextField(
                            contactController, 
                            'Phone Number', 
                            1, 
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(10),
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Phone number required';
                              if (value.length != 10) return 'Must be 10 digits';
                              return null;
                            }
                          ),
                          SizedBox(height: 16),
                          _buildModernTextField(addressController, 'Address / Landmark', 2, icon: Icons.location_on_outlined),
                        ],
                      ),
                    ),
                    SizedBox(height: 35),
                    FadeInUp(
                      duration: Duration(milliseconds: 600),
                      delay: Duration(milliseconds: 400),
                      child: GestureDetector(
                        onTap: () {
                          if (_formKey.currentState!.validate()) {
                            _showConfirmationDialog();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Please fill all fields correctly")),
                            );
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          height: 58,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [accentColor, themeColor],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(color: themeColor.withOpacity(0.3), blurRadius: 15, offset: Offset(0, 8)),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Submit Complaint',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Metropolis',
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.7),
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Lottie.asset('assets/Loading.json', width: 120, height: 120),
                        SizedBox(height: 10),
                        Text("Submitting Complaint...", style: TextStyle(fontWeight: FontWeight.bold, color: themeColor)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGlassCard(String title, IconData icon, List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey[100]!, width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Color(0xFF2E7D32)),
              SizedBox(width: 10),
              Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Metropolis', color: Colors.black87)),
            ],
          ),
          SizedBox(height: 15),
          Divider(color: Colors.grey[50], thickness: 1.5, height: 1),
          SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildModernTextField(TextEditingController controller, String hint, int maxLines, {TextInputType keyboardType = TextInputType.text, IconData? icon, List<TextInputFormatter>? inputFormatters, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator ?? (value) {
        if (value == null || value.isEmpty) return 'This field is required';
        return null;
      },
      style: TextStyle(fontFamily: 'Metropolis', fontSize: 16, color: Colors.black87),
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon, color: Colors.grey[400], size: 20) : null,
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey[100]!, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Color(0xFF2E7D32).withOpacity(0.5), width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildModernDropdown(String hint, List<String> items, String? selectedValue, ValueChanged<String?> onChanged) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[100]!, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          value: selectedValue,
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[400]),
          hint: Text(hint, style: TextStyle(color: Colors.grey[400], fontSize: 15, fontFamily: 'Metropolis')),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, style: TextStyle(fontSize: 16, color: Colors.black87, fontFamily: 'Metropolis')),
            );
          }).toList(),
          onChanged: onChanged,
          validator: (value) => value == null ? 'Selection required' : null,
          decoration: InputDecoration(border: InputBorder.none),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }
}