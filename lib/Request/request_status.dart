import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:dotted_line/dotted_line.dart';

class TruckOrderStatusPage extends StatefulWidget {
  final String orderStatus;

  TruckOrderStatusPage({required this.orderStatus});

  @override
  _TruckOrderStatusPageState createState() => _TruckOrderStatusPageState();
}

class _TruckOrderStatusPageState extends State<TruckOrderStatusPage> with SingleTickerProviderStateMixin {
  late int orderStatusIndex;
  late AnimationController _controller;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();

    orderStatusIndex = widget.orderStatus == "Processing"
        ? 0
        : widget.orderStatus == "On the Way"
        ? 1
        : 2;

    // Animation Controller for Bouncing Icons
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 700),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 0, end: 8).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF3D8842),
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            margin: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(Icons.arrow_back, color: Color(0xFF3D8842), size: 26),
            ),
          ),
        ),
        title: Text(
          "Track Your Order",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
            fontFamily: 'Metropolis',
          ),
        ),
        centerTitle: true,
      ),
      backgroundColor: Color(0xffc8e6c9),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.05),

            // Order Status Tracking with Animation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatusStep("Processing", FontAwesomeIcons.truckLoading, 0),

                Expanded(
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(
                      begin: Colors.grey[400],
                      end: orderStatusIndex >= 1 ? Colors.green[700] : Colors.grey[400],
                    ),
                    duration: Duration(seconds: 1),
                    builder: (context, color, child) {
                      return DottedLine(dashColor: color!);
                    },
                  ),
                ),

                _buildStatusStep("On the Way", FontAwesomeIcons.truckMoving, 1),

                Expanded(
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(
                      begin: Colors.grey[400],
                      end: orderStatusIndex >= 2 ? Colors.green[700] : Colors.grey[400],
                    ),
                    duration: Duration(seconds: 1),
                    builder: (context, color, child) {
                      return DottedLine(dashColor: color!);
                    },
                  ),
                ),

                _buildStatusStep("Delivered", FontAwesomeIcons.boxOpen, 2),
              ],
            ),

            SizedBox(height: 30),

            // Status Message with Fade-in Animation
            AnimatedOpacity(
              opacity: 1.0,
              duration: Duration(seconds: 2),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 500),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                ),
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _bounceAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, _bounceAnimation.value),
                          child: Icon(
                            orderStatusIndex == 0
                                ? FontAwesomeIcons.truckLoading
                                : orderStatusIndex == 1
                                ? FontAwesomeIcons.truckMoving
                                : FontAwesomeIcons.boxOpen,
                            size: 40,
                            color: Colors.green[700],
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 10),
                    Text(
                      widget.orderStatus == "Processing"
                          ? "Your order is being processed..."
                          : widget.orderStatus == "On the Way"
                          ? "Your truck is on the way!"
                          : "Your order has been delivered! 🚛📦",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: MediaQuery.of(context).size.height * 0.2),

            // Animated Thank You Image
            AnimatedOpacity(
              opacity: 1.0,
              duration: Duration(seconds: 2),
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Center(
                  child: Image.asset(
                    "assets/namaste.png",
                    height: MediaQuery.of(context).size.height * 0.15,
                  ),
                ),
              ),
            ),

            // Animated Thank You Text
            AnimatedOpacity(
              opacity: 1.0,
              duration: Duration(seconds: 2),
              child: Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Center(
                  child: Text(
                    "Thank You !!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Metropolis',
                      color: Color(0xff388e3d),
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusStep(String label, IconData icon, int step) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _bounceAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, orderStatusIndex == step ? _bounceAnimation.value : 0),
              child: Icon(
                icon,
                color: orderStatusIndex >= step ? Colors.green[700] : Colors.grey[400],
              ),
            );
          },
        ),
        Text(label),
      ],
    );
  }
}
