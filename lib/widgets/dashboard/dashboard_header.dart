import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/dashboard_provider.dart';
import '../../screens/leaderboard_screen.dart';

class DashboardHeader extends StatelessWidget {
  final DashboardProvider provider;

  const DashboardHeader({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final athleteName = provider.currentAthlete?.name ?? 'Guest';
    final athleteImageUrl = provider.currentAthlete?.imageUrl ?? 'https://i.pravatar.cc/150';

    return Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundImage: NetworkImage(athleteImageUrl),
        ),
        const SizedBox(width: 15),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Good Morning", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 16)),
            Text(
              athleteName,
              style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
            ),
          ],
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.emoji_events_outlined, size: 28, color: Colors.black54),
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const LeaderboardScreen()));
          },
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined, size: 28, color: Colors.black54),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No new notifications.")));
          },
        ),
      ],
    );
  }
}