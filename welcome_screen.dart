import 'package:flutter/material.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF239B91);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 118,
                height: 118,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDF3EF),
                  borderRadius: BorderRadius.circular(34),
                ),
                child: const Icon(Icons.water_drop_rounded, size: 76, color: teal),
              ),
              const SizedBox(height: 28),
              const Text(
                'B-SENSE',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                  color: teal,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Bladder Health Monitoring',
                style: TextStyle(fontSize: 16, color: Color(0xFF607875)),
              ),
              const SizedBox(height: 24),
              const Text(
                'Monitor your bladder health\\nwith smarter technology.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, height: 1.6, color: Color(0xFF526C68)),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  ),
                  child: const Text('Get Started', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
              const Text('B-SENSE • Prototype', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
