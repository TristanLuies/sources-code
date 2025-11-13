import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_service.dart';
import 'diary_page.dart';
import 'weather_page.dart';
import 'specialfeature_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  static const String id = 'HomePage';
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFF5DE0E6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF20B2AA),
        elevation: 0,
        title: const Text(
          'Personal App',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFFFD700)),
          onPressed: () async {
            final navigator = Navigator.of(context);
            await authService.signOut();
            if (!mounted) return;
            navigator.pushReplacement(
              MaterialPageRoute(builder: (context) => const LoginPage()),
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: _buildFeatureCard(
                context: context,
                title: 'Dairy',
                icon: _buildDiaryIcon(),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DiaryPage()),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _buildFeatureCard(
                context: context,
                title: 'Weather',
                icon: _buildWeatherIcon(),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const WeatherPage()),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _buildFeatureCard(
                context: context,
                title: 'Step Counter',
                icon: _buildStepCounterIcon(),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SpecialfeaturePage(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ======== Helper Widgets ========
  Widget _buildFeatureCard({
    required BuildContext context,
    required String title,
    required Widget icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [
            BoxShadow(
              color: Colors.black,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF5DE0E6),
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiaryIcon() {
    return Container(
      width: 160,
      height: 100,
      decoration: BoxDecoration(
        color: const Color(0xFF2F4F4F),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          // Spiral binding on the left
          Positioned(
            left: 12,
            top: 12,
            bottom: 12,
            child: Container(
              width: 12,
              decoration: BoxDecoration(
                color: const Color(0xFF32CD32),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  7,
                      (index) => Container(
                    width: 6,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFF228B22),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Orange diary page
          Positioned(
            left: 28,
            top: 12,
            right: 28,
            bottom: 12,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFA500),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Center(
                child: Text(
                  'DIARY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
          // Yellow bookmark
          Positioned(
            right: 28,
            top: 12,
            child: Container(
              width: 12,
              height: 35,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD700),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(4),
                  bottomRight: Radius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherIcon() {
    return Container(
      width: 160,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Column(
          children: [
            // Top row
            Expanded(
              child: Row(
                children: [
                  // Sun (top-left)
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFA500),
                      ),
                      child: const Icon(
                        Icons.wb_sunny,
                        color: Colors.white,
                        size: 35,
                      ),
                    ),
                  ),
                  // Water drop (top-right)
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF87CEEB),
                      ),
                      child: const Icon(
                        Icons.water_drop,
                        color: Colors.white,
                        size: 35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Bottom row
            Expanded(
              child: Row(
                children: [
                  // Snowflake (bottom-left)
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFB0C4DE),
                      ),
                      child: const Icon(
                        Icons.ac_unit,
                        color: Colors.white,
                        size: 35,
                      ),
                    ),
                  ),
                  // Wind (bottom-right)
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF708090),
                      ),
                      child: const Icon(
                        Icons.air,
                        color: Colors.white,
                        size: 35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCounterIcon() {
    return Container(
      width: 220,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300, width: 2),
      ),
      child: const Icon(
        Icons.directions_run,
        color: Colors.black,
        size: 60,
      ),
    );
  }
}