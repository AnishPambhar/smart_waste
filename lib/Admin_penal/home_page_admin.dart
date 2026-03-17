import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lottie/lottie.dart';
import 'package:smart_waste/Admin_penal/Driver/Driver_rag.dart';
import 'package:smart_waste/Admin_penal/Truck/add_truck.dart';
import 'package:smart_waste/Admin_penal/Truck/edit_truck.dart';
import 'package:smart_waste/Admin_penal/compailnets_history_adimin.dart';
import 'package:smart_waste/Admin_penal/manage_compalints.dart';
import 'package:smart_waste/Auth/login_page.dart';

class AdminHomePage extends StatefulWidget {
  @override
  _AdminHomePageState createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _currentIndex = 0;

  final List<Map<String, dynamic>> gridItems = [
    {"icon": FontAwesomeIcons.truckFront, "text": "Add Vehicle", "desc": "Register new trucks"},
    {"icon": FontAwesomeIcons.sliders, "text": "Manage Fleet", "desc": "Update truck status"},
    {"icon": FontAwesomeIcons.idCard, "text": "Staff Portal", "desc": "Register new drivers"},
    {"icon": FontAwesomeIcons.triangleExclamation, "text": "Live Complaints", "desc": "Resolve citizen issues"},
    {"icon": FontAwesomeIcons.clockRotateLeft, "text": "Past Records", "desc": "View history logs"},
  ];

  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.green[800]!;
    final accentColor = Color(0xFF1B5E20);

    return Scaffold(
      backgroundColor: Color(0xFFF4F7F4),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildAdminDashboard(themeColor, accentColor),
          _buildAnalyticsDashboard(themeColor, accentColor),
          _buildAdminProfile(themeColor, accentColor),
        ],
      ),
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: Colors.white,
        buttonBackgroundColor: themeColor,
        height: 65,
        items: [
          Icon(FontAwesomeIcons.house, size: 22, color: _currentIndex == 0 ? Colors.white : themeColor),
          Icon(FontAwesomeIcons.chartLine, size: 22, color: _currentIndex == 1 ? Colors.white : themeColor),
          Icon(FontAwesomeIcons.userGear, size: 22, color: _currentIndex == 2 ? Colors.white : themeColor),
        ],
        animationCurve: Curves.easeInOutQuint,
        animationDuration: Duration(milliseconds: 600),
        index: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  // --- TAB 1: DASHBOARD ---
  Widget _buildAdminDashboard(Color themeColor, Color accentColor) {
    return CustomScrollView(
      physics: BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar("Fleet Management", themeColor, accentColor, "SMC Control Center"),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 25, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Operational Core", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.grey[800])),
                Text("Active Systems", style: TextStyle(fontSize: 12, color: themeColor, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              childAspectRatio: 1.1,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return FadeInUp(
                  delay: Duration(milliseconds: 100 * index),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => _navigateToPage(index)),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: Offset(0, 10)),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: themeColor.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(gridItems[index]['icon'], size: 28, color: themeColor),
                          ),
                          SizedBox(height: 12),
                          Text(gridItems[index]['text'], style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey[800])),
                          SizedBox(height: 4),
                          Text(gridItems[index]['desc'], style: TextStyle(fontSize: 9, color: Colors.grey[400], fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                );
              },
              childCount: gridItems.length,
            ),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  // --- TAB 2: ANALYTICS ---
  Widget _buildAnalyticsDashboard(Color themeColor, Color accentColor) {
    return CustomScrollView(
      physics: BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar("Real-time Insights", themeColor, accentColor, "Data & Statistics"),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInUp(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [themeColor, accentColor]),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [BoxShadow(color: themeColor.withOpacity(0.3), blurRadius: 15, offset: Offset(0, 8))],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Total Waste Collected", style: TextStyle(color: Colors.white70, fontSize: 12)),
                            SizedBox(height: 5),
                            Text("1,284 Tons", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                          ],
                        ),
                        Icon(FontAwesomeIcons.dumpster, color: Colors.white24, size: 40),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 25),
                Text("Fleet Performance", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.grey[800])),
                SizedBox(height: 15),
                _buildAnalyticsCard("Active Trucks", "42 / 50", FontAwesomeIcons.truckFast, Colors.blue),
                _buildAnalyticsCard("Completed Routes", "128 Today", FontAwesomeIcons.route, Colors.orange),
                _buildAnalyticsCard("Pending Complaints", "08 Urgent", FontAwesomeIcons.circleExclamation, Colors.red),
                SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- TAB 3: ADMIN PROFILE ---
  Widget _buildAdminProfile(Color themeColor, Color accentColor) {
    return CustomScrollView(
      physics: BouncingScrollPhysics(),
      slivers: [
        _buildSliverAppBar("Administrator", themeColor, accentColor, "System Settings"),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                FadeInUp(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: Offset(0, 10))],
                    ),
                    child: Column(
                      children: [
                        _buildProfileTile(FontAwesomeIcons.userCheck, "Admin Name", "SMC Ops Head"),
                        Divider(height: 30),
                        _buildProfileTile(FontAwesomeIcons.envelope, "Email", "ops.admin@surat.gov.in"),
                        Divider(height: 30),
                        _buildProfileTile(FontAwesomeIcons.shieldHalved, "Security Level", "Tier 1 - Full Access"),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 25),
                _buildLogoutButton(),
                SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- COMMON WIDGETS ---
  Widget _buildSliverAppBar(String title, Color themeColor, Color accentColor, String subtitle) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: themeColor,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [themeColor, accentColor], begin: Alignment.topLeft, end: Alignment.bottomRight))),
            Positioned(right: -20, top: 20, child: Opacity(opacity: 0.1, child: Icon(FontAwesomeIcons.city, size: 180, color: Colors.white))),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset('assets/app_logo.png', height: 45),
                    Spacer(),
                    Text(subtitle, style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                    Text(title, style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsCard(String label, String value, IconData icon, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
      child: Row(
        children: [
          Container(padding: EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, size: 18, color: color)),
          SizedBox(width: 15),
          Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[700])),
          Spacer(),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.grey[800])),
        ],
      ),
    );
  }

  Widget _buildProfileTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.green[800]),
        SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w600)),
            Text(value, style: TextStyle(fontSize: 15, color: Colors.grey[800], fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return FadeInUp(
      child: InkWell(
        onTap: () => _showPremiumLogoutDialog(),
        child: Container(
          width: double.infinity,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(colors: [Colors.red[600]!, Colors.red[900]!]),
            boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.2), blurRadius: 15, offset: Offset(0, 8))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(FontAwesomeIcons.powerOff, color: Colors.white, size: 18),
              SizedBox(width: 12),
              Text("TEMINATE SESSION", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  void _showPremiumLogoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(25),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 120,
                width: 120,
                child: Lottie.asset('assets/coins.json', repeat: false), // Using a safe animation
              ),
              SizedBox(height: 15),
              Text("Security Warning", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.grey[800])),
              SizedBox(height: 10),
              Text(
                "Are you sure you want to terminate the secure admin session and exit the control center?",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[500], fontSize: 14, height: 1.5),
              ),
              SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                      child: Text("CANCEL", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700])),
                    ),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        FirebaseAuth.instance.signOut();
                        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginPage()), (route) => false);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[700],
                        padding: EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 0,
                      ),
                      child: Text("LOGOUT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navigateToPage(int index) {
    switch (index) {
      case 0: return AddTruckPage();
      case 1: return TruckManagementPage();
      case 2: return DriverRegistrationPage();
      case 3: return ManageComplaintsPage();
      case 4: return ManageComplaintsHistory();
      default: return AdminHomePage();
    }
  }
}
