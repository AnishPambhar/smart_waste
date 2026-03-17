import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  _FeedbackPageState createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  int _rating = 0;
  bool _isSubmitting = false;
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();

  void _submitFeedback() {
    if (!_formKey.currentState!.validate()) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select a rating")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // Simulate network delay
    Future.delayed(Duration(seconds: 2), () {
      setState(() => _isSubmitting = false);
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
                  child: Lottie.asset(
                    'assets/Done.json',
                    repeat: false,
                  ),
                ),
                Text(
                  "Thank You!",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green[800]),
                ),
                SizedBox(height: 10),
                Text(
                  "Your feedback helps us improve\nSurat's cleanliness services.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                SizedBox(height: 25),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Pop dialog
                    Navigator.pop(context); // Pop feedback page
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  child: Text("Done", style: TextStyle(fontWeight: FontWeight.bold)),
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
                "Feedback",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Metropolis',
                ),
              ),
              Text(
                "Help us serve Surat better",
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
                      child: _buildInfoSection(),
                    ),
                    SizedBox(height: 20),
                    FadeInDown(
                      duration: Duration(milliseconds: 600),
                      delay: Duration(milliseconds: 200),
                      child: _buildRatingSection(),
                    ),
                    SizedBox(height: 20),
                    FadeInDown(
                      duration: Duration(milliseconds: 600),
                      delay: Duration(milliseconds: 400),
                      child: _buildMessageSection(),
                    ),
                    SizedBox(height: 35),
                    FadeInUp(
                      duration: Duration(milliseconds: 600),
                      delay: Duration(milliseconds: 600),
                      child: _buildSubmitButton(themeColor, accentColor),
                    ),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Lottie.asset('assets/Loading.json', width: 120, height: 120),
                      SizedBox(height: 10),
                      Text("Sending Feedback...", style: TextStyle(fontWeight: FontWeight.bold, color: themeColor)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: Offset(0, 8)),
        ],
        border: Border.all(color: Colors.grey[50]!, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(FontAwesomeIcons.userPen, "Your Identity"),
          SizedBox(height: 20),
          _buildModernTextField(_nameController, "Full Name", 1, Icons.person_outline),
          SizedBox(height: 16),
          _buildModernTextField(
            _phoneController, 
            "Phone Number", 
            1, 
            Icons.phone_outlined,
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
          _buildModernTextField(_emailController, "Email (Optional)", 1, Icons.alternate_email, keyboardType: TextInputType.emailAddress, isRequired: false),
        ],
      ),
    );
  }

  Widget _buildRatingSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: Offset(0, 8)),
        ],
        border: Border.all(color: Colors.grey[50]!, width: 1.5),
      ),
      child: Column(
        children: [
          _buildSectionHeader(FontAwesomeIcons.solidStar, "Rate Our Service"),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              bool isSelected = index < _rating;
              return GestureDetector(
                onTap: () => setState(() => _rating = index + 1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    child: Icon(
                      isSelected ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: isSelected ? Colors.amber[600] : Colors.grey[200],
                      size: 45,
                    ),
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 10),
          Text(
            _getRatingText(),
            style: TextStyle(color: Colors.grey[500], fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _getRatingText() {
    switch (_rating) {
      case 1: return "Dissatisfied";
      case 2: return "Neutral";
      case 3: return "Good";
      case 4: return "Very Good";
      case 5: return "Excellent!";
      default: return "Select rating";
    }
  }

  Widget _buildMessageSection() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: Offset(0, 8)),
        ],
        border: Border.all(color: Colors.grey[50]!, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(FontAwesomeIcons.commentDots, "Your Message"),
          SizedBox(height: 15),
          _buildModernTextField(_feedbackController, "Tell us what you liked or how we can improve...", 5, null),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(Color themeColor, Color accentColor) {
    return GestureDetector(
      onTap: _submitFeedback,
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
          'Submit Feedback',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Metropolis',
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Color(0xFF2E7D32)),
        SizedBox(width: 12),
        Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Metropolis', color: Colors.black87)),
      ],
    );
  }

  Widget _buildModernTextField(TextEditingController controller, String hint, int maxLines, IconData? icon, {TextInputType keyboardType = TextInputType.text, List<TextInputFormatter>? inputFormatters, String? Function(String?)? validator, bool isRequired = true}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: isRequired ? (validator ?? (value) {
        if (value == null || value.isEmpty) return 'This field is required';
        return null;
      }) : null,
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
}
