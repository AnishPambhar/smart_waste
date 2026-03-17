import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_waste/Auth/login_page.dart';

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.green[700]!;
    final secondaryColor = Colors.green[900]!;

    return Scaffold(
      backgroundColor: Color(0xFFF4F7F4),
      body: CustomScrollView(
        physics: BouncingScrollPhysics(),
        slivers: [
          // PREMIUM INTEGRATED HEADER
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            backgroundColor: themeColor,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: [StretchMode.zoomBackground, StretchMode.blurBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Abstract Background pattern/gradient
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [secondaryColor, themeColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  // Subtle Animated Orbs for visual depth
                  Positioned(
                    top: -50,
                    right: -50,
                    child: FadeInDown(
                      duration: Duration(seconds: 2),
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  
                  // Profile Content
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 60),
                      FadeInDown(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white.withOpacity(0.2), width: 8),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.all(3),
                              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: CircleAvatar(
                                radius: 48,
                                backgroundColor: Colors.grey[100],
                                child: Icon(FontAwesomeIcons.solidUser, size: 40, color: themeColor),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                                child: Icon(Icons.verified, color: Colors.white, size: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 15),
                      FadeInUp(
                        child: Column(
                          children: [
                            Text(
                              "Digital Citizen",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Metropolis',
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(height: 5),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "SMC ID: 2024-SURAT-8842",
                                style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // SCROLLABLE CONTENT
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFFF4F7F4),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader("PERSONAL ACCOUNT"),
                    _buildPremiumCard([
                      _buildProfileItem(FontAwesomeIcons.phone, "Mobile Number", "+91 98765 43210"),
                      _buildDivider(),
                      _buildProfileItem(FontAwesomeIcons.envelope, "Official Email", "citizen@surat.gov.in"),
                      _buildDivider(),
                      _buildProfileItem(FontAwesomeIcons.mapLocationDot, "Allocated Zone", "Adajan - Pal Zone"),
                    ]),
                    
                    SizedBox(height: 30),
                    _buildSectionHeader("APPLICATION SETTINGS"),
                    _buildPremiumCard([
                      _buildProfileItem(FontAwesomeIcons.bell, "Smart Notifications", "Push & Alerts", isToggle: true, toggleValue: true),
                      _buildDivider(),
                      _buildProfileItem(FontAwesomeIcons.language, "Primary Language", "English / Hindi"),
                      _buildDivider(),
                      _buildProfileItem(FontAwesomeIcons.moon, "Night Appearance", "Automatic", isToggle: true, toggleValue: false),
                    ]),
                    
                    SizedBox(height: 30),
                    _buildSectionHeader("SMC ASSISTANCE"),
                    _buildPremiumCard([
                      _buildProfileItem(FontAwesomeIcons.circleQuestion, "Interactive Help Center", "Online 24/7"),
                      _buildDivider(),
                      _buildProfileItem(FontAwesomeIcons.shieldHalved, "Privacy & Data Policy", "GDPR Compliant"),
                    ]),
                    
                    SizedBox(height: 40),
                    FadeInUp(
                      child: Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: LinearGradient(colors: [Colors.red[400]!, Colors.red[700]!]),
                          boxShadow: [
                            BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 15, offset: Offset(0, 8)),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await FirebaseAuth.instance.signOut();
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => LoginPage()),
                              (route) => false,
                            );
                          },
                          icon: Icon(Icons.power_settings_new_rounded, color: Colors.white),
                          label: Text("SECURE LOGOUT", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.5)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Center(
                      child: Text(
                        "App Build v1.0.24 (Stable)",
                        style: TextStyle(color: Colors.grey[400], fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Colors.green[800],
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildPremiumCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: Offset(0, 10)),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, thickness: 0.5, color: Colors.grey[100], indent: 60);
  }

  Widget _buildProfileItem(IconData icon, String title, String value, {bool isToggle = false, bool toggleValue = false}) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, size: 18, color: Colors.green[700]),
          ),
          SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.grey[800])),
                SizedBox(height: 2),
                Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[500])),
              ],
            ),
          ),
          if (isToggle)
            Transform.scale(
              scale: 0.8,
              child: Switch(
                value: toggleValue,
                onChanged: (v) {},
                activeColor: Colors.green[700],
                activeTrackColor: Colors.green[100],
              ),
            )
          else
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey[300]),
        ],
      ),
    );
  }
}
