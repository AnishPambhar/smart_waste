import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';

class CommunityPage extends StatefulWidget {
  @override
  _CommunityPageState createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  bool _isPosting = false;
  final TextEditingController _postController = TextEditingController();

  final List<Map<String, dynamic>> successStories = [
    {
      "title": "Adajan Clean Drive",
      "image": "https://img.freepik.com/free-photo/volunteers-collecting-garbage-park_23-2148177309.jpg",
      "author": "SMC Volunteer Club",
      "likes": 124,
    },
    {
      "title": "Vesu Zero-Waste Initiative",
      "image": "https://img.freepik.com/free-photo/medium-shot-people-collecting-trash_23-2149174620.jpg",
      "author": "Vesu Green Force",
      "likes": 89,
    },
  ];

  late List<Map<String, dynamic>> communityPosts;

  @override
  void initState() {
    super.initState();
    communityPosts = [
      {
        "user": "Sneha Patel",
        "avatar": "S",
        "time": "2 hours ago",
        "content": "Just finished a morning clean-up with my neighbors in Piplod. Collected 5 bags of plastic!",
        "image": "https://img.freepik.com/free-photo/community-volunteers-collecting-garbage_23-2148530374.jpg",
        "likes": 45,
        "comments": 12,
      },
      {
        "user": "Rahul Mehta",
        "avatar": "R",
        "time": "5 hours ago",
        "content": "Reported a major waste pile today via the app. Gratitude to SMC for quick response and clearing it in 3 hours. #CleanSurat",
        "image": null,
        "likes": 112,
        "comments": 8,
      },
      {
        "user": "Surat NGO Connect",
        "avatar": "N",
        "time": "Yesterday",
        "content": "Hosting a tree plantation drive this weekend in Varachha. Join us to make Surat greener! 🌳",
        "image": "https://img.freepik.com/free-photo/group-people-planting-tree-park_23-2148530386.jpg",
        "likes": 230,
        "comments": 45,
      },
    ];
  }

  void _addNewPost() {
    if (_postController.text.trim().isEmpty) return;

    setState(() => _isPosting = true);

    // Simulate network delay
    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        communityPosts.insert(0, {
          "user": "Me (You)",
          "avatar": "M",
          "time": "Just now",
          "content": _postController.text,
          "image": null,
          "likes": 0,
          "comments": 0,
        });
        _isPosting = false;
        _postController.clear();
      });
      Navigator.pop(context); // Close bottom sheet
      _showSuccessDialog();
    });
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
                  "Shared Successfully!",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green[800]),
                ),
                SizedBox(height: 10),
                Text(
                  "Your achievement has been shared with the SMC community. Keep it up!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                SizedBox(height: 25),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  child: Text("Awesome", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showShareAchievementSheet() {
    final themeColor = Color(0xFF2E7D32);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            padding: EdgeInsets.fromLTRB(25, 20, 25, MediaQuery.of(context).viewInsets.bottom + 20),
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  SizedBox(height: 25),
                  Text(
                    "Share Achievement",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Inspire others by sharing your contribution towards a cleaner city.",
                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                  ),
                  SizedBox(height: 25),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey[100]!),
                    ),
                    child: TextField(
                      controller: _postController,
                      maxLines: 5,
                      style: TextStyle(fontSize: 15, color: Colors.black87),
                      decoration: InputDecoration(
                        hintText: "What did you achieve today? (e.g., Cleaned my street, recycled plastic...)",
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(color: themeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.image_outlined, color: themeColor, size: 24),
                      ),
                      SizedBox(width: 15),
                      Text("Attach Evidence", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[600])),
                      Spacer(),
                      Text("(Optional)", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                    ],
                  ),
                  SizedBox(height: 30),
                  GestureDetector(
                    onTap: () {
                      if (!_isPosting) {
                        setModalState(() => _isPosting = true);
                        _addNewPost();
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [themeColor, Color(0xFF4CAF50)]),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: themeColor.withOpacity(0.3), blurRadius: 15, offset: Offset(0, 8))],
                      ),
                      alignment: Alignment.center,
                      child: _isPosting
                          ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text("Share with City", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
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
                "SMC Community",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Metropolis',
                ),
              ),
              Text(
                "Together for a Cleaner City",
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            _buildCommunityStats(),
            SizedBox(height: 25),
            _buildSectionHeader("Success Stories"),
            _buildSuccessStoriesSlider(),
            SizedBox(height: 25),
            _buildSectionHeader("Community Feed"),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20),
              itemCount: communityPosts.length,
              itemBuilder: (context, index) {
                return FadeInUp(
                  key: ValueKey(communityPosts[index]['content']), // Force refresh for new items
                  delay: Duration(milliseconds: index * 100),
                  child: _buildPostCard(communityPosts[index]),
                );
              },
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showShareAchievementSheet,
        backgroundColor: themeColor,
        icon: Icon(Icons.add, color: Colors.white),
        label: Text("Share Achievement", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildCommunityStats() {
    return FadeInDown(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 15, offset: Offset(0, 8)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(FontAwesomeIcons.trashCan, "540T", "Collected"),
            _verticalDivider(),
            _buildStatItem(FontAwesomeIcons.tree, "1.2K", "Planted"),
            _verticalDivider(),
            _buildStatItem(FontAwesomeIcons.users, "15K+", "Members"),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.white70),
        SizedBox(height: 8),
        Text(value, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(height: 40, width: 1, color: Colors.white24);
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 0, 25, 15),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87, fontFamily: 'Metropolis'),
      ),
    );
  }

  Widget _buildSuccessStoriesSlider() {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: BouncingScrollPhysics(),
        padding: EdgeInsets.only(left: 20, right: 10),
        itemCount: successStories.length,
        itemBuilder: (context, index) {
          final story = successStories[index];
          return FadeInRight(
            delay: Duration(milliseconds: index * 200),
            child: Container(
              width: 300,
              margin: EdgeInsets.only(right: 15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                image: DecorationImage(
                  image: NetworkImage(story['image']),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(Colors.black38, BlendMode.darken),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story['title'],
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Text(story['author'], style: TextStyle(color: Colors.white70, fontSize: 12)),
                        Spacer(),
                        Icon(Icons.favorite, color: Colors.red[300], size: 16),
                        SizedBox(width: 4),
                        Text(story['likes'].toString(), style: TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey[100]!, width: 1),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  radius: 20,
                  child: Text(
                    post['avatar'],
                    style: TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post['user'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(post['time'], style: TextStyle(color: Colors.grey[400], fontSize: 11)),
                  ],
                ),
                Spacer(),
                Icon(Icons.more_horiz, color: Colors.grey[400]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              post['content'],
              style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.4),
            ),
          ),
          if (post['image'] != null)
            ClipRRect(
              child: Image.network(
                post['image'],
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildInteractionItem(Icons.favorite_border, post['likes'].toString()),
                SizedBox(width: 20),
                _buildInteractionItem(Icons.chat_bubble_outline, post['comments'].toString()),
                Spacer(),
                Icon(Icons.bookmark_border, color: Colors.grey[400], size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionItem(IconData icon, String count) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        SizedBox(width: 6),
        Text(count, style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
