import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:animate_do/animate_do.dart';

class RewardsPage extends StatefulWidget {
  @override
  _RewardsPageState createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> {
  int _currentBalance = 2300;
  bool _isClaiming = false;

  void _claimReward(String title, int cost) {
    if (_currentBalance < cost) {
      _showErrorSnackBar("Insufficient points to claim $title");
      return;
    }

    setState(() => _isClaiming = true);

    // Simulate network delay
    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        _currentBalance -= cost;
        _isClaiming = false;
      });
      _showClaimSuccessDialog(title);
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

  void _showClaimSuccessDialog(String title) {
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
                  height: 180,
                  width: 180,
                  child: Lottie.asset(
                    'assets/Done.json', 
                    repeat: false,
                  ),
                ),
                Text(
                  "Goal Achieved!",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green[800]),
                ),
                SizedBox(height: 10),
                Text(
                  "You have successfully redeemed\n$title",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                SizedBox(height: 25),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  child: Text("Close", style: TextStyle(fontWeight: FontWeight.bold)),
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
    final themeColor = Colors.green[700]!;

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
                "SMC Rewards",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Metropolis',
                ),
              ),
              Text(
                "Contribution for a Cleaner Surat",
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // **SMC Points Wallet**
                FadeInDown(
                  child: Container(
                    margin: EdgeInsets.all(20),
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.white, Color(0xFFE8F5E9)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: Offset(0, 10)),
                      ],
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "SMC Reward Points",
                                  style: TextStyle(color: Colors.grey[500], fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 6),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      _currentBalance.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},'),
                                      style: TextStyle(
                                        fontSize: 36,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.black87,
                                        fontFamily: 'Metropolis',
                                      ),
                                    ),
                                    Container(
                                      margin: EdgeInsets.only(bottom: 8, left: 8),
                                      child: Text(
                                        "Pts",
                                        style: TextStyle(color: themeColor, fontWeight: FontWeight.w900, fontSize: 16),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Lottie.asset("assets/coins.json", width: 70, height: 70),
                          ],
                        ),
                        SizedBox(height: 25),
                        Container(height: 1.5, color: Colors.green.withOpacity(0.05)),
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _statusIcon(FontAwesomeIcons.clockRotateLeft, "History"),
                            _verticalDivider(),
                            _statusIcon(FontAwesomeIcons.circleInfo, "Rules"),
                            _verticalDivider(),
                            _statusIcon(FontAwesomeIcons.certificate, "Badges"),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // **Sustainable Challenges**
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                  child: Row(
                    children: [
                      Icon(FontAwesomeIcons.seedling, size: 16, color: Colors.green[400]),
                      SizedBox(width: 10),
                      Text(
                        "Contribution Challenges",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(
                  height: 190,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: BouncingScrollPhysics(),
                    padding: EdgeInsets.only(left: 20, right: 10),
                    children: [
                      _buildChallengeCard("Plastic Disposal", "Dispose 20kg plastic", 0.6, 500),
                      _buildChallengeCard("Clean Neighborhood", "Report 5 waste points", 0.4, 200),
                      _buildChallengeCard("Tree Plantation", "Adopt 1 SMC Sapling", 0.8, 1000),
                    ],
                  ),
                ),

                // **SMC Benefits**
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 30, 24, 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "SMC Citizen Benefits",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      Text("View All", style: TextStyle(color: themeColor, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ),

                GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 40),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.76,
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 18,
                  ),
                  itemCount: 4,
                  itemBuilder: (context, index) {
                    return _buildRewardItem(index);
                  },
                ),
              ],
            ),
          ),
          if (_isClaiming)
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.8),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Lottie.asset('assets/Loading.json', width: 120, height: 120),
                      SizedBox(height: 10),
                      Text(
                        "Processing Redemption...",
                        style: TextStyle(fontWeight: FontWeight.bold, color: themeColor, fontSize: 16),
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

  Widget _statusIcon(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 22, color: Colors.green[800]?.withOpacity(0.6)),
        SizedBox(height: 8),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(height: 35, width: 1, color: Colors.green.withOpacity(0.1));
  }

  Widget _buildChallengeCard(String title, String subtitle, double progress, int points) {
    final themeColor = Colors.green[700]!;
    return FadeInRight(
      child: Container(
        width: 280,
        margin: EdgeInsets.only(right: 15, bottom: 10, top: 5),
        padding: EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.grey[50]!, width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                    Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(8)),
                      child: Text("+$points", style: TextStyle(color: Colors.orange[700], fontSize: 10, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                SizedBox(height: 6),
                Text(subtitle, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              ],
            ),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${(progress * 100).toInt()}% Achievement", style: TextStyle(color: themeColor, fontSize: 11, fontWeight: FontWeight.bold)),
                    Text("Impactful!", style: TextStyle(color: Colors.grey[400], fontSize: 10)),
                  ],
                ),
                SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Color(0xFFE8F5E9),
                    color: themeColor,
                    minHeight: 8,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildRewardItem(int index) {
    final titles = ["Property Tax Rebate", "City Bus Pass", "Organic Sapling", "Green Bin Kit"];
    final costs = [1500, 800, 300, 1000];
    final icons = [FontAwesomeIcons.buildingColumns, FontAwesomeIcons.bus, FontAwesomeIcons.leaf, FontAwesomeIcons.trashCan];
    final colors = [Colors.indigo, Colors.teal, Colors.green, Colors.brown];

    return FadeInUp(
      delay: Duration(milliseconds: index * 100),
      child: Container(
        padding: EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.grey[50]!, width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 10)),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors[index].withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icons[index], color: colors[index].withOpacity(0.8), size: 24),
            ),
            SizedBox(height: 12),
            Text(titles[index], textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
            SizedBox(height: 4),
            Text("${costs[index]} Pts", style: TextStyle(color: Colors.orange[700], fontSize: 12, fontWeight: FontWeight.bold)),
            Spacer(),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton(
                onPressed: () => _claimReward(titles[index], costs[index]),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text("Redeem", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
