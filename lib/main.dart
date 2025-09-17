import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'providers/dashboard_provider.dart';
import 'screens/test_recorder_screen.dart'; // Import the recorder screen

void main() {
  runApp(
    // The Provider is still here to support the app's structure
    ChangeNotifierProvider(
      create: (context) => DashboardProvider(),
      child: const AthelyticsApp(),
    ),
  );
}

class AthelyticsApp extends StatelessWidget {
  const AthelyticsApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Athelytics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange,
        scaffoldBackgroundColor: Colors.grey[100],
        fontFamily: GoogleFonts.poppins().fontFamily,
      ),
      // The app will now start the test recorder with the REAR camera,
      // simulating the start of a sprint test.
      home: const TestRecorderScreen(
        preferredCamera: CameraLensDirection.back,
      ),
    );
  }
}

