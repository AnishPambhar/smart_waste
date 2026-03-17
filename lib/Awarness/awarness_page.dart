import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AwarenessProgramPage extends StatefulWidget {
  @override
  _AwarenessProgramPageState createState() => _AwarenessProgramPageState();
}

class _AwarenessProgramPageState extends State<AwarenessProgramPage> {
  final List<Map<String, dynamic>> programs = [
    {
      "title": "Clean City Campaign",
      "date": "25th March 2025",
      "time": "10:00 AM - 12:00 PM",
      "location": "SMC Community Hall",
      "description": "A comprehensive session lead by SMC health officials regarding the 'Swachh Bharat' mission's city-wide implementation. We will discuss waste segregation at source and new community composting initiatives.",
      "category": "Community",
      "icon": FontAwesomeIcons.peopleGroup,
      "color": Colors.blue[400]
    },
    {
      "title": "Waste Management Workshop",
      "date": "30th March 2025",
      "time": "2:00 PM - 4:00 PM",
      "location": "Green Park, Surat",
      "description": "Hands-on workshop demonstrating how to turn kitchen waste into organic manure. Experts will show various home-composting kits and techniques suitable for urban apartments.",
      "category": "Workshop",
      "icon": FontAwesomeIcons.recycle,
      "color": Colors.green[400]
    },
    {
      "title": "Plastic-Free Surat Drive",
      "date": "5th April 2025",
      "time": "11:00 AM - 1:00 PM",
      "location": "Surat Municipal Office",
      "description": "Join the movement to make Surat plastic-free. This drive focuses on educating small business owners about sustainable alternatives to single-use plastics.",
      "category": "Environment",
      "icon": FontAwesomeIcons.leaf,
      "color": Colors.teal[400]
    },
    {
      "title": "Digital Waste Tracking",
      "date": "10th April 2025",
      "time": "4:00 PM - 5:30 PM",
      "location": "Online Webinar",
      "description": "Learn how to use the SMC Smart Waste app efficiently to track your garbage collection, report issues, and earn reward points for being a responsible citizen.",
      "category": "Technology",
      "icon": FontAwesomeIcons.mobileScreenButton,
      "color": Colors.indigo[400]
    }
  ];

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
                "SMC Awareness",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Metropolis',
                ),
              ),
              Text(
                "Clean City, Green Future",
                style: TextStyle(fontSize: 12, color: Colors.white70, letterSpacing: 1),
              ),
            ],
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, 25, 20, 30),
        child: Column(
          children: List.generate(programs.length, (index) {
            return _buildProgramCard(programs[index], index);
          }),
        ),
      ),
    );
  }

  Widget _buildProgramCard(Map<String, dynamic> item, int index) {
    final categoryColor = item['color'] as Color;

    return FadeInUp(
      delay: Duration(milliseconds: index * 150),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AwarenessDetailsPage(program: item)),
          );
        },
        child: Container(
          margin: EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.grey[50]!, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Stack(
              children: [
                Positioned(
                  right: -15,
                  top: -15,
                  child: Icon(
                    item['icon'],
                    size: 100,
                    color: categoryColor.withOpacity(0.05),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: categoryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item['category'].toUpperCase(),
                          style: TextStyle(
                            color: categoryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      SizedBox(height: 15),
                      Text(
                        item['title'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          fontFamily: 'Metropolis',
                        ),
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          _buildMiniInfo(Icons.calendar_today_rounded, item['date']),
                          SizedBox(width: 15),
                          _buildMiniInfo(Icons.location_on_rounded, item['location'], isFlexible: true),
                        ],
                      ),
                      SizedBox(height: 20),
                      Divider(color: Colors.grey[100], height: 1),
                      SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Join Program",
                            style: TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: Color(0xFF2E7D32),
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniInfo(IconData icon, String text, {bool isFlexible = false}) {
    Widget content = Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[400]),
        SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );

    return isFlexible ? Flexible(child: content) : content;
  }
}

class AwarenessDetailsPage extends StatelessWidget {
  final Map<String, dynamic> program;

  AwarenessDetailsPage({required this.program});

  @override
  Widget build(BuildContext context) {
    final themeColor = Color(0xFF2E7D32);
    final categoryColor = program['color'] as Color;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        physics: BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            elevation: 0,
            backgroundColor: themeColor,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black26,
                child: IconButton(
                  icon: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [themeColor, Color(0xFF4CAF50)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: FadeInDown(
                    child: Icon(
                      program['icon'],
                      size: 100,
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeInUp(
              child: Container(
                padding: EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                transform: Matrix4.translationValues(0, -40, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: categoryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        program['category'].toUpperCase(),
                        style: TextStyle(color: categoryColor, fontSize: 11, fontWeight: FontWeight.w900),
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      program['title'],
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'Metropolis'),
                    ),
                    SizedBox(height: 25),
                    _buildDetailRow(Icons.calendar_month_rounded, "Date", program['date']),
                    _buildDetailRow(Icons.access_time_filled_rounded, "Time", program['time']),
                    _buildDetailRow(Icons.location_on_rounded, "Venue", program['location']),
                    SizedBox(height: 25),
                    Text(
                      "About the Program",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    SizedBox(height: 15),
                    Text(
                      program['description'],
                      style: TextStyle(fontSize: 15, color: Colors.black54, height: 1.6, fontFamily: 'Metropolis'),
                    ),
                    SizedBox(height: 40),
                    GestureDetector(
                      onTap: () {
                        // Registration Logic
                      },
                      child: Container(
                        width: double.infinity,
                        height: 58,
                        decoration: BoxDecoration(
                          color: themeColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: themeColor.withOpacity(0.3), blurRadius: 15, offset: Offset(0, 8)),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Register Now",
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Metropolis'),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Color(0xFF2E7D32), size: 20),
          ),
          SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 12, fontWeight: FontWeight.bold)),
              Text(value, style: TextStyle(color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
