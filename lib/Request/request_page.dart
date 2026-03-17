import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';

class RequestPage extends StatefulWidget {
  const RequestPage({super.key});

  @override
  _RequestPageState createState() => _RequestPageState();
}

class _RequestPageState extends State<RequestPage> {
  final _formKey = GlobalKey<FormState>();
  String? selectedZone;
  String? selectedArea;
  String? selectedTruckCategory;
  bool _isSubmitting = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();

  final Map<String, List<String>> zoneAreas = {
    "Central Zone": ["Chowk Bazar", "Nanpura", "Gopipura", "Walled City"],
    "South Zone": ["Udhna", "Pandesara", "Bamroli", "Vesu"],
    "North Zone": ["Amroli", "Katargam", "Fulpada", "Variav"],
    "East Zone": ["Varachha", "Kapodra", "Puna", "Yogi Chowk"],
    "West Zone": ["Adajan", "Pal", "Rander", "Jahangirpura"],
    "South West Zone": ["Athwa", "Piplod", "Dumas", "Althan"],
  };

  void _submitRequest() {
    if (!_formKey.currentState!.validate()) return;
    if (selectedTruckCategory == null) {
      _showErrorSnackBar("Please select a truck category");
      return;
    }

    setState(() => _isSubmitting = true);

    // Simulate network delay
    Future.delayed(Duration(seconds: 2), () {
      setState(() => _isSubmitting = false);
      _showSuccessDialog();
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccessDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      transitionDuration: Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.elasticOut),
          child: AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 150,
                  width: 150,
                  child: Lottie.asset('assets/Done.json', repeat: false),
                ),
                Text(
                  "Request Successful!",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green[800]),
                ),
                SizedBox(height: 10),
                Text(
                  "Your collection request has been sent.\nSMC Truck will visit shortly.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                SizedBox(height: 25),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  child: Text("Got it", style: TextStyle(fontWeight: FontWeight.bold)),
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
                "Truck Collection",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Metropolis'),
              ),
              Text(
                "Request on-door waste pickup",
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
                    FadeInDown(duration: Duration(milliseconds: 600), child: _buildTruckSelection()),
                    SizedBox(height: 25),
                    FadeInDown(duration: Duration(milliseconds: 600), delay: Duration(milliseconds: 200), child: _buildContactSection()),
                    SizedBox(height: 25),
                    FadeInDown(duration: Duration(milliseconds: 600), delay: Duration(milliseconds: 400), child: _buildLocationSection()),
                    SizedBox(height: 35),
                    FadeInUp(duration: Duration(milliseconds: 600), delay: Duration(milliseconds: 600), child: _buildSubmitButton(themeColor)),
                  ],
                ),
              ),
            ),
          ),
          if (_isSubmitting)
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.8),
                child: Center(
                  child: Lottie.asset('assets/Loading.json', width: 120, height: 120),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTruckSelection() {
    List<Map<String, String>> trucks = [
      {"title": "Small Truck", "image": "assets/small_truck.png", "cap": "1 Ton"},
      {"title": "Medium Truck", "image": "assets/medium_truck.png", "cap": "3 Ton"},
      {"title": "Large Truck", "image": "assets/large_truck.png", "cap": "5+ Ton"},
    ];

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: Offset(0, 8))],
        border: Border.all(color: Colors.grey[50]!, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(Icons.local_shipping_rounded, "Choose Truck Type"),
          SizedBox(height: 20),
          Row(
            children: trucks.map((truck) {
              bool isSelected = selectedTruckCategory == truck["title"];
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => selectedTruckCategory = truck["title"]),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    padding: EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.green[50] : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? Colors.green[400]! : Colors.grey[100]!, width: 2),
                    ),
                    child: Column(
                      children: [
                        Image.asset(truck["image"]!, width: 50, height: 50),
                        SizedBox(height: 10),
                        Text(truck["title"]!, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isSelected ? Colors.green[800] : Colors.black87)),
                        Text(truck["cap"]!, style: TextStyle(fontSize: 8, color: Colors.grey[500])),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: Offset(0, 8))],
        border: Border.all(color: Colors.grey[50]!, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(Icons.person_pin_rounded, "Contact Details"),
          SizedBox(height: 20),
          _buildModernTextField(_nameController, "Full Name", 1, Icons.person_outline),
          SizedBox(height: 16),
          _buildModernTextField(
            _phoneController, 
            "Phone Number", 
            1, 
            Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [LengthLimitingTextInputFormatter(10), FilteringTextInputFormatter.digitsOnly],
            validator: (val) => (val?.length == 10) ? null : "Must be 10 digits",
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: Offset(0, 8))],
        border: Border.all(color: Colors.grey[50]!, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(Icons.location_on_rounded, "Pickup Location"),
          SizedBox(height: 20),
          _buildModernDropdown("Select Zone", zoneAreas.keys.toList(), selectedZone, (val) {
            setState(() { selectedZone = val; selectedArea = null; });
          }),
          SizedBox(height: 16),
          if (selectedZone != null)
            _buildModernDropdown("Select Area", zoneAreas[selectedZone]!, selectedArea, (val) {
              setState(() => selectedArea = val);
            }),
          SizedBox(height: 16),
          _buildModernTextField(_addressController, "Exact Street Address", 2, Icons.map_outlined),
          SizedBox(height: 16),
          _buildModernTextField(_detailsController, "Add details (Special instructions)", 3, null, isRequired: false),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(Color themeColor) {
    return GestureDetector(
      onTap: _submitRequest,
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF4CAF50), themeColor]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: themeColor.withOpacity(0.3), blurRadius: 15, offset: Offset(0, 8))],
        ),
        alignment: Alignment.center,
        child: Text("Submit Request", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Metropolis')),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(children: [
      Icon(icon, size: 20, color: Color(0xFF2E7D32)),
      SizedBox(width: 12),
      Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87)),
    ]);
  }

  Widget _buildModernTextField(TextEditingController controller, String hint, int maxLines, IconData? icon, {TextInputType keyboardType = TextInputType.text, List<TextInputFormatter>? inputFormatters, String? Function(String?)? validator, bool isRequired = true}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: isRequired ? (validator ?? (val) => (val == null || val.isEmpty) ? "Required" : null) : null,
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon, color: Colors.grey[400], size: 20) : null,
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        contentPadding: EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildModernDropdown(String hint, List<String> items, String? val, ValueChanged<String?> onChanged) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(15)),
      child: DropdownButtonFormField<String>(
        value: val,
        hint: Text(hint, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(fontSize: 14)))).toList(),
        onChanged: onChanged,
        validator: (v) => v == null ? "Required" : null,
        decoration: InputDecoration(border: InputBorder.none),
      ),
    );
  }
}
