import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:smart_waste/Awarness/awarness_page.dart';
import 'package:smart_waste/ChatBox/chatbox.dart';
import 'package:smart_waste/Complaint_page/complaint_box_page.dart';
import 'package:smart_waste/Complaint_page/complaint_history.dart';
import 'package:smart_waste/Feedback/feedback_page.dart';
import 'package:smart_waste/LeaderBoard/leader_board.dart';
import 'package:smart_waste/Request/request_page.dart';
import 'package:smart_waste/Request/request_tracking_page.dart';
import 'package:smart_waste/Reward/reward_page.dart';
import 'package:smart_waste/Scheudling/scheduling_page.dart';
import 'package:smart_waste/dustbin_track/dustbin_tracker_page.dart';
import 'package:smart_waste/Community/community_page.dart';
import 'package:smart_waste/tracking/map_tracking.dart';
import 'package:smart_waste/screens/profile_page.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<String> sliderImages = [
    'assets/poster1.jpg',
    'assets/poster2.jpg',
    'assets/poster3.jpg',
  ];

  final List<Map<String, dynamic>> gridItems = [
    {"icon": FontAwesomeIcons.route, "text": "Truck location"},
    {"icon": FontAwesomeIcons.truckMoving, "text": "Collection Schedule"},
    {"icon": FontAwesomeIcons.commentDots, "text": "Complaint Box"},
    {"icon": FontAwesomeIcons.history, "text": "Complaint History"},
    {"icon": FontAwesomeIcons.coins, "text": "Earn Reward"},
    {"icon": FontAwesomeIcons.trashRestoreAlt, "text": "Dustbin Tracking"},
    {"icon": FontAwesomeIcons.comments, "text": "Feedback"},
    {"icon": FontAwesomeIcons.bullhorn, "text": "Spread Awareness"},
    {"icon": FontAwesomeIcons.truckArrowRight, "text": "Request Truck"},
    {"icon": FontAwesomeIcons.listCheck, "text": "View Requests"},
    {"icon": FontAwesomeIcons.trophy, "text": "Leaderboard"},
    {"icon": FontAwesomeIcons.users, "text": "Community"},
  ];

  int _carouselIndex = 0;

  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.green[700]!;

    return Scaffold(
      backgroundColor: Color(0xFFF9FBF9),
      body: _currentIndex == 0 ? _buildHomeBody(themeColor) : ProfilePage(),
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: Color(0xFFE8F5E9),
        buttonBackgroundColor: Colors.white,
        height: 60,
        index: _currentIndex,
        items: [
          Icon(FontAwesomeIcons.home, size: 22, color: themeColor),
          Icon(FontAwesomeIcons.solidUser, size: 22, color: themeColor),
        ],
        animationCurve: Curves.easeInOut,
        animationDuration: Duration(milliseconds: 400),
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => WasteChatbotPage()));
        },
        backgroundColor: themeColor,
        elevation: 4,
        child: Icon(Icons.chat, color: Colors.white),
      ),
    );
  }

  Widget _buildHomeBody(Color themeColor) {
    return Column(
      children: [
        Container(
          height: 140,
          padding: EdgeInsets.fromLTRB(20, 40, 20, 20),
          decoration: BoxDecoration(
            color: themeColor,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            boxShadow: [
              BoxShadow(color: themeColor.withOpacity(0.3), blurRadius: 15, offset: Offset(0, 8)),
            ],
          ),
          child: Row(
            children: [
              Image.asset('assets/app_logo.png', height: 60),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Smart Waste",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, fontFamily: 'Metropolis'),
                    ),
                    Text(
                      "Clean Surat, Green Surat",
                      style: TextStyle(fontSize: 12, color: Colors.white70, letterSpacing: 1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              children: [
                SizedBox(height: 25),
                CarouselSlider(
                  options: CarouselOptions(
                    height: 190,
                    autoPlay: true,
                    enlargeCenterPage: true,
                    viewportFraction: 0.92,
                    aspectRatio: 2.0,
                    onPageChanged: (index, reason) {
                      setState(() {
                        _carouselIndex = index;
                      });
                    },
                  ),
                  items: sliderImages.map((imageUrl) {
                    return Container(
                      margin: EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 15,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          imageUrl, 
                          fit: BoxFit.cover, 
                          width: MediaQuery.of(context).size.width,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: sliderImages.asMap().entries.map((entry) {
                    return AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      width: _carouselIndex == entry.key ? 20 : 8,
                      height: 8,
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: _carouselIndex == entry.key 
                            ? themeColor 
                            : themeColor.withOpacity(0.2),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 25),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: gridItems.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.92,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemBuilder: (context, index) {
                      return _buildMinimalServiceCard(index);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMinimalServiceCard(int index) {
    final item = gridItems[index];
    final themeColor = Colors.green[700]!;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => _navigateToPage(index)),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 10,
              offset: Offset(4, 4),
            ),
            BoxShadow(
              color: Colors.white,
              blurRadius: 10,
              offset: Offset(-4, -4),
            ),
          ],
          border: Border.all(color: Colors.green[50]!, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item['icon'], size: 28, color: themeColor),
            SizedBox(height: 10),
            Text(
              item['text'],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: 'Metropolis',
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navigateToPage(int index) {
    switch (index) {
      case 0:
        return DustbinTruckTrackingPage();
      case 1:
        return TruckSchedulingPage();
      case 2:
        return ComplaintBoxPage();
      case 3:
        return ComplaintHistoryPage();
      case 4:
        return RewardsPage();
      case 5:
        return DustbinTrackingPage();
      case 6:
        return FeedbackPage();
      case 7:
        return AwarenessProgramPage();
      case 8:
        return RequestPage();
      case 9:
        return TruckRequestsPage();
      case 10:
        return LeaderboardPage();
      case 11:
        return CommunityPage();
      default:
        return HomePage();
    }
  }
}
