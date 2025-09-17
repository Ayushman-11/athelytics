import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class VideoProcessingScreen extends StatefulWidget {
  final String videoPath;

  const VideoProcessingScreen({super.key, required this.videoPath});

  @override
  _VideoProcessingScreenState createState() => _VideoProcessingScreenState();
}

class _VideoProcessingScreenState extends State<VideoProcessingScreen> {
  late VideoPlayerController _videoController;
  bool _isProcessing = false;
  int _repCount = 0;
  String _status = "Ready to analyze";
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    _videoController = VideoPlayerController.file(File(widget.videoPath));
    await _videoController.initialize();
    setState(() {});
    _videoController.play();
    _videoController.setLooping(true);
  }

  Future<void> _analyzeVideo() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _status = "Uploading video...";
      _progress = 0.1;
    });

    try {
      // Upload video to backend
      _updateStatus("Uploading to server...", 0.3);
      final response = await _sendVideoToBackend(widget.videoPath);

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        setState(() {
          _repCount = result['rep_count'] ?? 0;
          _status = "Analysis complete!";
          _progress = 1.0;
        });
      } else {
        setState(() {
          _status = "Error: ${response.statusCode}";
          _progress = 0.0;
        });
      }
    } catch (e) {
      setState(() {
        _status = "Error: $e";
        _progress = 0.0;
      });
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<http.Response> _sendVideoToBackend(String videoPath) async {
    // Create multipart request
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('http://your-python-backend.com/analyze-squats'),
    );

    // Add video file
    request.files.add(await http.MultipartFile.fromPath(
      'video',
      videoPath,
    ));

    // Send request
    var response = await request.send();

    // Get response
    return await http.Response.fromStream(response);
  }

  void _updateStatus(String status, double progress) {
    if (mounted) {
      setState(() {
        _status = status;
        _progress = progress;
      });
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Squat Analysis"),
        backgroundColor: Colors.blue[700],
      ),
      body: Column(
        children: [
          // Status and results panel
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Column(
              children: [
                Text(
                  _status,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                if (_isProcessing)
                  LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                const SizedBox(height: 10),
                Text(
                  "Squats Counted: $_repCount",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),

          // Video preview
          Expanded(
            child: Center(
              child: _videoController.value.isInitialized
                  ? AspectRatio(
                aspectRatio: _videoController.value.aspectRatio,
                child: VideoPlayer(_videoController),
              )
                  : const CircularProgressIndicator(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isProcessing ? null : _analyzeVideo,
        label: Text(_isProcessing ? "Analyzing..." : "Analyze Squats"),
        icon: _isProcessing
            ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.0
            )
        )
            : const Icon(Icons.analytics),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}