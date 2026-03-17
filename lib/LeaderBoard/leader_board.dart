import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class LeaderboardPage extends StatelessWidget {
  final List<Map<String, dynamic>> citizens = [
    {"name": "Hardik Shah", "points": 4850, "rank": 1},
    {"name": "Anjali Patel", "points": 4620, "rank": 2},
    {"name": "Suresh Mehta", "points": 4410, "rank": 3},
    {"name": "Priya Gopi", "points": 4200, "rank": 4},
    {"name": "Vikram Desai", "points": 3950, "rank": 5},
    {"name": "Sneha Katargam", "points": 3800, "rank": 6},
    {"name": "Rajesh Vesu", "points": 3650, "rank": 7},
    {"name": "Kavita Adajan", "points": 3500, "rank": 8},
    {"name": "Manoj Rander", "points": 3400, "rank": 9},
    {"name": "Deepak Athwa", "points": 3250, "rank": 10},
    {"name": "Nisha Piplod", "points": 3100, "rank": 11},
    {"name": "Amit Amroli", "points": 2950, "rank": 12},
    {"name": "Riya Varachha", "points": 2800, "rank": 13},
    {"name": "Hiren Katas", "points": 2700, "rank": 14},
    {"name": "Sonal Pal", "points": 2600, "rank": 15},
  ];

  final Map<String, dynamic> currentUser = {"name": "Me (You)", "points": 2300, "rank": 35};

  @override
  Widget build(BuildContext context) {
    final themeColor = Color(0xFF2E7D32);
    final topThree = citizens.take(3).toList();
    final remaining = citizens.skip(3).toList();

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
                "Leaderboard",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Metropolis',
                ),
              ),
              Text(
                "SMC Top Contributors",
                style: TextStyle(fontSize: 12, color: Colors.white70, letterSpacing: 1),
              ),
            ],
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: Column(
        children: [
          // **Podium Section**
          FadeInDown(
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildPodiumItem(topThree[1], 120, Colors.grey[300]!, "2"),
                  _buildPodiumItem(topThree[0], 150, Colors.amber[400]!, "1"),
                  _buildPodiumItem(topThree[2], 100, Colors.brown[300]!, "3"),
                ],
              ),
            ),
          ),

          // **List Section**
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: Offset(0, -10)),
                ],
              ),
              child: ListView.builder(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20, 30, 20, 100),
                itemCount: remaining.length,
                itemBuilder: (context, index) {
                  return FadeInUp(
                    delay: Duration(milliseconds: index * 50),
                    child: _buildRankItem(remaining[index]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildCurrentUserSticky(themeColor),
    );
  }

  Widget _buildPodiumItem(Map<String, dynamic> user, double height, Color color, String rank) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: EdgeInsets.only(top: 10),
              child: CircleAvatar(
                radius: rank == "1" ? 40 : 35,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: rank == "1" ? 37 : 32,
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Text(
                    user["name"].toString().substring(0, 1),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                  ),
                ),
              ),
            ),
            if (rank == "1")
              Icon(FontAwesomeIcons.crown, color: Colors.amber, size: 24),
          ],
        ),
        SizedBox(height: 10),
        Text(user["name"], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
        Text("${user["points"]} Pts", style: TextStyle(fontSize: 11, color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
        SizedBox(height: 15),
        Container(
          width: 70,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Center(
            child: Text(
              rank,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRankItem(Map<String, dynamic> user) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[50]!, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: Color(0xFFE8F5E9),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user["rank"].toString(),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2E7D32)),
              ),
            ),
          ),
          SizedBox(width: 15),
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey[100],
            child: Text(user["name"].toString().substring(0, 1), style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.bold)),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Text(
              user["name"],
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
            ),
          ),
          Text(
            "${user["points"]} Pts",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.green[800]),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentUserSticky(Color themeColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 25, vertical: 20),
      decoration: BoxDecoration(
        color: themeColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white24,
              shape: BoxShape.circle,
            ),
            child: Text(
              "#${currentUser["rank"]}",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          SizedBox(width: 15),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Your Ranking", style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text(currentUser["name"], style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          Spacer(),
          Text(
            "${currentUser["points"]} Pts",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
    );
  }
}
