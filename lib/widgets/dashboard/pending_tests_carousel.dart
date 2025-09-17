import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/dashboard_provider.dart';
import 'test_card.dart';

class PendingTestsCarousel extends StatefulWidget {
  final DashboardProvider provider;
  const PendingTestsCarousel({super.key, required this.provider});

  @override
  _PendingTestsCarouselState createState() => _PendingTestsCarouselState();
}

class _PendingTestsCarouselState extends State<PendingTestsCarousel> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85, initialPage: 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pendingTests = widget.provider.pendingTests;
    if (pendingTests.isEmpty) {
      return Container(
        height: 250,
        alignment: Alignment.center,
        child: Text("Great job! No pending tests.", style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey)),
      );
    }

    return SizedBox(
      height: 250,
      child: PageView.builder(
        controller: _pageController,
        itemCount: pendingTests.length,
        itemBuilder: (context, index) {
          final test = pendingTests[index];
          return AnimatedBuilder(
            animation: _pageController,
            builder: (context, child) {
              double value = 1.0;
              if (_pageController.position.haveDimensions) {
                value = (_pageController.page! - index);
                value = (1 - (value.abs() * 0.15)).clamp(0.85, 1.0);
              }
              return Center(
                child: SizedBox(
                  height: Curves.easeOut.transform(value) * 250,
                  child: child,
                ),
              );
            },
            child: TestCard(test: test, provider: widget.provider),
          );
        },
      ),
    );
  }
}