import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'https://your-backend-api.com/api';

  Future<Map<String, dynamic>> analyzePerformance(List<Map<String, dynamic>> poseData) async {
    // For prototype purposes, this service returns a mock response.
    // Replace this with a real HTTP call when your backend is ready.
    print("Sending ${poseData.length} frames to MOCK API...");
    await Future.delayed(const Duration(seconds: 3));
    print("Received MOCK response.");
    return {
      "score": "48.1 cm",
      "status": "Verified",
      "feedback": "Great explosiveness! Try to land softer.",
    };
  }
}
