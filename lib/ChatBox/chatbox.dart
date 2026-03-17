import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_waste/tracking/map_tracking.dart';
import 'package:smart_waste/Complaint_page/complaint_history.dart';

class WasteChatbotPage extends StatefulWidget {
  @override
  _WasteChatbotPageState createState() => _WasteChatbotPageState();
}

class _WasteChatbotPageState extends State<WasteChatbotPage> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _showOverlay = false;

  // REVERTED TO HUGGINGFACE API
  static const String apiUrl = "https://api-inference.huggingface.co/models/facebook/blenderbot-400M-distill";
  static const String apiKey = "YOUR_API_KEY";

  // Fixed Questions and their "Fake" Immediate Responses
  final Map<String, String> _fixedResponses = {
    "How to segregate waste?": "Namaste! Use the Green bin for kitchen waste and the Blue bin for plastic/paper. Together we can keep Surat clean!",
    "Track SMC truck": "I am opening the live GPS tracking for your garbage collection truck. Please hold on...",
    "SMC Complaint numbers": "Accessing your complaint history and official helpline details. Redirecting you now...",
    "Recycling tips": "Rinse your recyclables before disposal! Clean waste is much easier for SMC to process and recycle."
  };

  @override
  void initState() {
    super.initState();
    _messages.add({
      "text": "Namaste! I am your AI Smart Assistance. How can I help you keep Surat clean today?",
      "isBot": true,
      "time": DateTime.now()
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 600),
          curve: Curves.easeOutQuart,
        );
      }
    });
  }

  // Handles manual typing - Calls HuggingFace API
  Future<void> _handleManualMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = text.trim();
    setState(() {
      _messages.add({"text": userMessage, "isBot": false, "time": DateTime.now()});
      _isTyping = true;
      _controller.clear();
    });
    _scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          "Authorization": apiKey,
          "Content-Type": "application/json",
        },
        body: jsonEncode({"inputs": userMessage}),
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String botResponse = (data is List && data.isNotEmpty && data[0]['generated_text'] != null)
            ? data[0]['generated_text']
            : "I'm processing your request. Could you please rephrase?";
        
        _showBotResponse(botResponse);
      } else {
        _handleBotError("Service active but busy. Please try again or use the quick buttons.");
      }
    } catch (e) {
      _handleBotError("Network unstable. Please check your data.");
    }
  }

  // Handles Suggestion Chips - Instant Responses + Special Actions
  void _handleFixedQuestion(String question) {
    if (_isTyping) return; // Prevent multiple taps

    setState(() {
      _messages.add({"text": question, "isBot": false, "time": DateTime.now()});
      _isTyping = true;
    });
    _scrollToBottom();

    Future.delayed(Duration(milliseconds: 1200), () {
      _showBotResponse(_fixedResponses[question] ?? "Processing your request...");

      if (question == "Track SMC truck" || question == "SMC Complaint numbers") {
        setState(() => _showOverlay = true);
        
        Future.delayed(Duration(seconds: 2), () {
          if (mounted) {
            setState(() => _showOverlay = false);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => question == "Track SMC truck" 
                  ? DustbinTruckTrackingPage() 
                  : ComplaintHistoryPage()
              ),
            );
          }
        });
      }
    });
  }

  void _showBotResponse(String text) {
    if (mounted) {
      setState(() {
        _messages.add({"text": text.trim(), "isBot": true, "time": DateTime.now()});
        _isTyping = false;
      });
      _scrollToBottom();
    }
  }

  void _handleBotError(String errorText) {
    if (mounted) {
      setState(() {
        _messages.add({"text": errorText, "isBot": true, "isError": true, "time": DateTime.now()});
        _isTyping = false;
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Color(0xFF1B5E20);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: Color(0xFFF9FBF9),
          resizeToAvoidBottomInset: true, // Crucial for keyboard handling
          appBar: AppBar(
            toolbarHeight: 80,
            backgroundColor: themeColor,
            elevation: 0,
            leadingWidth: 55,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: IconButton(
                icon: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                  child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            title: Row(
              children: [
                Pulse(
                  infinite: true,
                  child: CircleAvatar(backgroundColor: Colors.white, radius: 18, child: Icon(FontAwesomeIcons.robot, color: themeColor, size: 16)),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Smart Assistance", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Metropolis')),
                      Text("Online Helpdesk", style: TextStyle(fontSize: 10, color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(icon: Icon(Icons.cleaning_services_rounded, color: Colors.white70), onPressed: () => setState(() => _messages.removeRange(1, _messages.length))),
              SizedBox(width: 8),
            ],
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 25),
                  physics: BouncingScrollPhysics(),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) => _buildMessageBubble(_messages[index]),
                ),
              ),

              // IMPROVED TYPING INDICATOR (Inside Column, but handled gracefully)
              AnimatedContainer(
                duration: Duration(milliseconds: 300),
                height: _isTyping ? 30 : 0,
                child: _isTyping 
                  ? FadeInLeft(
                      duration: Duration(milliseconds: 300),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 20, right: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Flexible(
                              child: Text(
                                "Assistant is thinking", 
                                style: TextStyle(fontSize: 10, color: Colors.grey[400], fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: 8),
                            Lottie.asset('assets/Typing.json', width: 30, height: 15),
                          ],
                        ),
                      ),
                    )
                  : SizedBox.shrink(),
              ),

              SizedBox(height: 8),
              
              // Suggestion Chips with flexible constraints
              Visibility(
                visible: MediaQuery.of(context).viewInsets.bottom == 0,
                child: Container(
                  height: 42,
                  margin: EdgeInsets.only(bottom: 12),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    physics: BouncingScrollPhysics(),
                    children: _fixedResponses.keys.map((question) => _buildSuggestionChip(question)).toList(),
                  ),
                ),
              ),

              // Input Bar
              _buildInputSection(themeColor),
            ],
          ),
        ),
        
        // CENTER LOADING OVERLAY
        if (_showOverlay)
          Container(
            color: Colors.black54,
            child: Center(
              child: ZoomIn(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(35), boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20)]),
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(color: themeColor, strokeWidth: 5, strokeCap: StrokeCap.round),
                    ),
                    SizedBox(height: 25),
                    Text("CONNECTING TO SMC...", style: GoogleFonts.montserrat(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg) {
    bool isBot = msg['isBot'];
    bool isError = msg['isError'] ?? false;
    return FadeInUp(
      duration: Duration(milliseconds: 400),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(
          mainAxisAlignment: isBot ? MainAxisAlignment.start : MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (isBot) Padding(padding: const EdgeInsets.only(right: 8, bottom: 2), child: CircleAvatar(radius: 12, backgroundColor: isError ? Colors.red[50] : Color(0xFFE8F5E9), child: Icon(isError ? Icons.warning_rounded : FontAwesomeIcons.robot, size: 10, color: isError ? Colors.red : Color(0xFF2E7D32)))),
            Flexible(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isBot ? Colors.white : Color(0xFF2E7D32),
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20), bottomLeft: isBot ? Radius.zero : Radius.circular(20), bottomRight: isBot ? Radius.circular(20) : Radius.zero),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: Offset(0, 4))],
                  border: isBot ? Border.all(color: Colors.grey[100]!) : null,
                ),
                child: Text(msg['text'], style: TextStyle(color: isBot ? (isError ? Colors.red[700] : Colors.black87) : Colors.white, fontSize: 13, height: 1.4, fontFamily: 'Metropolis')),
              ),
            ),
            if (!isBot) Padding(padding: const EdgeInsets.only(left: 8, bottom: 2), child: CircleAvatar(radius: 12, backgroundColor: Colors.white, child: Icon(Icons.person, size: 14, color: Colors.grey[400]))),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return ZoomIn(
      child: GestureDetector(
        onTap: () => _handleFixedQuestion(text),
        child: Container(
          margin: EdgeInsets.only(right: 10),
          padding: EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.green[50]!), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)]),
          child: Text(text, style: TextStyle(color: Color(0xFF2E7D32), fontSize: 11, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildInputSection(Color themeColor) {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: Offset(0, 5))]),
                child: TextField(
                  controller: _controller,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(hintText: "Ask Smart Assistance...", hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13), border: InputBorder.none, contentPadding: EdgeInsets.symmetric(vertical: 15)),
                  onSubmitted: _handleManualMessage,
                ),
              ),
            ),
            SizedBox(width: 10),
            GestureDetector(
              onTap: () => _handleManualMessage(_controller.text),
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF43A047), themeColor]), shape: BoxShape.circle, boxShadow: [BoxShadow(color: themeColor.withOpacity(0.3), blurRadius: 10, offset: Offset(0, 5))]),
                child: Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
