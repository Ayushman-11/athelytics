import 'dart:async';
import 'package:athelytics/screens/video_process_screen.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/api_service.dart';
import 'video_process_screen.dart'; // --- ADD THIS IMPORT ---

class TestRecorderScreen extends StatefulWidget {
  final CameraLensDirection preferredCamera;

  const TestRecorderScreen({
    super.key,
    this.preferredCamera = CameraLensDirection.front,
  });

  @override
  _TestRecorderScreenState createState() => _TestRecorderScreenState();
}

class _TestRecorderScreenState extends State<TestRecorderScreen> {
  CameraController? _cameraController;
  late PoseDetector _poseDetector;
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();

  bool _isProcessing = false;
  bool _isRecording = false;
  bool _showCountdown = false;
  int _countdown = 3;
  Timer? _timer;

  List<Pose> _detectedPoses = [];
  final List<Map<String, dynamic>> _poseDataHistory = [];

  final Duration _frameProcessingInterval = const Duration(milliseconds: 100);
  DateTime? _lastFrameProcessedTime;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    if (await Permission.camera.request().isGranted) {
      final options = PoseDetectorOptions(model: PoseDetectionModel.base, mode: PoseDetectionMode.stream);
      _poseDetector = PoseDetector(options: options);

      final cameras = await availableCameras();
      final selectedCamera = cameras.firstWhere(
            (camera) => camera.lensDirection == widget.preferredCamera,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(selectedCamera, ResolutionPreset.medium, enableAudio: false);
      await _cameraController!.initialize();
      if (!mounted) return;
      _cameraController!.startImageStream((image) => _processCameraImage(image, selectedCamera.sensorOrientation));
      setState(() {});
    } else {
      print("Camera permission denied.");
    }
  }

  Future<void> _processCameraImage(CameraImage image, int sensorOrientation) async {
    final currentTime = DateTime.now();
    if (_lastFrameProcessedTime != null && currentTime.difference(_lastFrameProcessedTime!) < _frameProcessingInterval) {
      return;
    }

    if (_isProcessing) return;
    _isProcessing = true;
    _lastFrameProcessedTime = currentTime;

    final inputImageRotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    if (inputImageRotation == null) {
      _isProcessing = false;
      return;
    }

    final inputImage = InputImage.fromBytes(
      bytes: image.planes.first.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: inputImageRotation,
        format: InputImageFormat.nv21,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );

    final poses = await _poseDetector.processImage(inputImage);

    if (_isRecording && poses.isNotEmpty) {
      final pose = poses.first;
      final Map<String, dynamic> frameData = {
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'landmarks': <String, dynamic>{},
      };
      pose.landmarks.forEach((key, landmark) {
        frameData['landmarks']![key.name] = {'x': landmark.x, 'y': landmark.y, 'z': landmark.z, 'likelihood': landmark.likelihood};
      });
      _poseDataHistory.add(frameData);
    }

    if (mounted) {
      setState(() => _detectedPoses = poses);
    }

    _isProcessing = false;
  }

  // --- UPDATED METHOD TO NAVIGATE TO THE NEW SCREEN ---
  Future<void> _pickVideoFromGallery() async {
    // We don't need to stop the image stream if we are navigating away
    // as the screen will be disposed.

    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);

    if (video != null) {
      // Pause the camera controller before navigating
      await _cameraController?.pausePreview();

      if (!mounted) return;
      // Navigate to the new video processing screen
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => VideoProcessingScreen(videoPath: video.path),
        ),
      );

      // Resume camera preview when returning to this screen
      await _cameraController?.resumePreview();

    } else {
      print('No video selected.');
    }
  }


  void _startCountdown() {
    setState(() {
      _showCountdown = true;
      _countdown = 3;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown == 1) {
        timer.cancel();
        setState(() {
          _showCountdown = false;
          _startRecording();
        });
      } else {
        setState(() => _countdown--);
      }
    });
  }

  void _startRecording() {
    _poseDataHistory.clear();
    setState(() => _isRecording = true);
  }

  Future<void> _finishTest() async {
    setState(() => _isRecording = false);

    if (_poseDataHistory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No movement detected.")));
      return;
    }

    showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator()));

    try {
      final results = await _apiService.analyzePerformance(_poseDataHistory);
      Navigator.of(context).pop();
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Test Complete"),
          content: Text("Score: ${results['score']}\nFeedback: ${results['feedback']}"),
          actions: [TextButton(child: const Text("OK"), onPressed: () => Navigator.of(context).pop())],
        ),
      );
    } catch (e) {
      Navigator.of(context).pop();
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Analysis Failed"),
          content: Text(e.toString()),
          actions: [TextButton(child: const Text("OK"), onPressed: () => Navigator.of(context).pop())],
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.dispose();
    _poseDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Scaffold(body: Center(child: Text("Initializing Camera...")));
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_cameraController!),
          CustomPaint(painter: PosePainter(_detectedPoses, _cameraController!.value.previewSize!)),
          if (_showCountdown)
            Center(
              child: Text(
                '$_countdown',
                style: const TextStyle(fontSize: 120, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  FloatingActionButton(
                    heroTag: 'gallery',
                    onPressed: _isRecording ? null : _pickVideoFromGallery,
                    backgroundColor: _isRecording ? Colors.grey[400] : Colors.white,
                    child: Icon(
                      Icons.video_library,
                      color: _isRecording ? Colors.white : Colors.black,
                    ),
                  ),
                  _isRecording
                      ? FloatingActionButton.large(
                      onPressed: _finishTest,
                      backgroundColor: Colors.red,
                      child: const Icon(Icons.stop, color: Colors.white))
                      : FloatingActionButton.large(
                      onPressed: _startCountdown,
                      child: const Icon(Icons.play_arrow)),
                  const SizedBox(width: 56),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class PosePainter extends CustomPainter {
  final List<Pose> poses;
  final Size imageSize;
  PosePainter(this.poses, this.imageSize);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 5
      ..style = PaintingStyle.fill;

    final double scaleX = size.width / imageSize.height;
    final double scaleY = size.height / imageSize.width;

    for (final pose in poses) {
      for (final landmark in pose.landmarks.values) {
        final double x = size.width - (landmark.x * scaleX);
        final double y = landmark.y * scaleY;
        canvas.drawCircle(Offset(x, y), 3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant PosePainter oldDelegate) {
    return true;
  }
}

