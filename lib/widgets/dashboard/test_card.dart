import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/assessment_test.dart';
import '../../providers/dashboard_provider.dart';
import '../../screens/dashboard_screen.dart';

class TestCard extends StatelessWidget {
  final AssessmentTest test;
  final DashboardProvider provider;
  const TestCard({Key? key, required this.test, required this.provider}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: GestureDetector(
        onTap: () => showDialog(context: context, builder: (context) => StartTestDialog(test: test)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(test.backgroundImageUrl, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.black.withOpacity(0.6), Colors.transparent, Colors.black.withOpacity(0.8)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)),
                      child: Text(test.category, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black)),
                    ),
                    const Spacer(),
                    Text(test.title, style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2)),
                    const SizedBox(height: 8),

                    // FIX: Changed Row to a Column to prevent overflow
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoChip(Icons.timer_outlined, "Time Limit: ${test.duration} min"),
                        const SizedBox(height: 4),
                        _buildInfoChip(Icons.update, "Cooldown: ${test.cooldown.inDays} days"),
                      ],
                    ),
                    const SizedBox(height: 12),

                    ElevatedButton(
                      onPressed: () => provider.completeTest(test.id),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                      child: const Text("Mark as Complete"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper for the small info chips
  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(width: 4),
        Text(text, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

