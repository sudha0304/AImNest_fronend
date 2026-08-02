import 'package:flutter/material.dart';
import '../auth/login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  "assets/images/splash_background.png",
                  fit: BoxFit.cover,
                ),

                // Make background brighter
                Container(
                  color: Colors.white.withOpacity(0.20),
                ),
              ],
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const Spacer(),

                  // Logo (No White Background)
                  Center(
                    child: Image.asset(
                      "assets/images/almnest_logo.png",
                      width: 360,
                      height: 360,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 35),

                  // Title
                  const Text(
                    "AlmNest",
                    style: TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w800,
                      color: Color(0xff143D8F),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Subtitle
                  const Text(
                    "Your Journey to Success",
                    style: TextStyle(
                      fontSize: 21,
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 55),

                  // Feature Icons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      buildIcon(Icons.menu_book),
                      buildIcon(Icons.groups),
                      buildIcon(Icons.lightbulb_outline),
                      buildIcon(Icons.track_changes),
                      buildIcon(Icons.work_outline),
                      buildIcon(Icons.bar_chart),
                    ],
                  ),

                  const SizedBox(height: 70),

                  // Continue Button
                  SizedBox(
                    width: double.infinity,
                    height: 70,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 15,
                        backgroundColor: const Color(0xff123A8C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "CONTINUE",
                            style: TextStyle(
                              fontSize: 23,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 15),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget buildIcon(IconData icon) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.12),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(
        icon,
        color: const Color(0xff123A8C),
        size: 28,
      ),
    );
  }
}
