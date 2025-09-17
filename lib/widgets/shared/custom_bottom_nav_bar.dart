import 'package:flutter/material.dart';
import '../../providers/dashboard_provider.dart';

class CustomBottomNavBar extends StatelessWidget {
  final DashboardProvider provider;

  const CustomBottomNavBar({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2128),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // The three remaining navigation items
          _buildNavItem(Icons.home_filled, 0),
          _buildNavItem(Icons.star_rate, 1),
          _buildNavItem(Icons.person_outline, 2),
        ],
      ),
    );
  }

  // Helper widget to create each tappable icon
  Widget _buildNavItem(IconData icon, int index) {
    return InkWell(
      onTap: () => provider.changeNavIndex(index),
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // Uses the provider's state to highlight the selected icon
          color: provider.selectedIndex == index ? Colors.green.shade400 : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}