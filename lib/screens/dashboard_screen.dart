import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/assessment_test.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/dashboard/dashboard_header.dart';
import '../widgets/dashboard/pending_tests_carousel.dart';
import '../widgets/shared/custom_bottom_nav_bar.dart';
import '../widgets/shared/section_title.dart';
import 'package:google_fonts/google_fonts.dart';
import 'test_recorder_screen.dart'; // Import the recorder screen

class AthleteDashboardScreen extends StatefulWidget {
  const AthleteDashboardScreen({Key? key}) : super(key: key);

  @override
  _AthleteDashboardScreenState createState() => _AthleteDashboardScreenState();
}

class _AthleteDashboardScreenState extends State<AthleteDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return Scaffold(
          backgroundColor: const Color(0xFFF7F7F7),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: DashboardHeader(provider: provider),
                  ),
                  const SizedBox(height: 30),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: SectionTitle(
                      title: "Pending Assessments",
                      count: "(${provider.pendingTests.length})",
                    ),
                  ),
                  const SizedBox(height: 15),
                  PendingTestsCarousel(provider: provider),
                ],
              ),
            ),
          ),
          bottomNavigationBar: CustomBottomNavBar(provider: provider),
        );
      },
    );
  }
}

class StartTestDialog extends StatelessWidget {
  final AssessmentTest test;
  const StartTestDialog({Key? key, required this.test}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Center(child: Text(test.title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold))),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildInfoRow(Icons.category_outlined, "Category: ${test.category}"),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.timer_outlined, "Time Limit: ${test.duration} min"),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.update, "Cooldown: ${test.cooldown.inDays} days"),
        ],
      ),
      actions: [
        TextButton(child: const Text("Cancel"), onPressed: () => Navigator.of(context).pop()),
        ElevatedButton(
          child: const Text("Start Test"),
          // FIX: Navigate to the TestRecorderScreen using Navigator.push
          onPressed: () {
            Navigator.of(context).pop(); // Close the dialog first
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const TestRecorderScreen(),
              ),
            );
          },
        ),
      ],
      actionsAlignment: MainAxisAlignment.spaceAround,
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(children: [
      Icon(icon, color: Colors.grey.shade600, size: 20),
      const SizedBox(width: 12),
      Text(text, style: const TextStyle(fontSize: 16)),
    ]);
  }
}

