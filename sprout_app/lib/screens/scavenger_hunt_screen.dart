import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:audioplayers/audioplayers.dart';
import '../utils/sound_synth.dart';

class ScavengerHuntScreen extends StatefulWidget {
  const ScavengerHuntScreen({super.key});

  @override
  State<ScavengerHuntScreen> createState() => _ScavengerHuntScreenState();
}

class _ScavengerHuntScreenState extends State<ScavengerHuntScreen> with TickerProviderStateMixin {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _hasCameraPermission = true;
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Hunt targets list
  final List<Map<String, String>> _huntTargets = [
    {'name': 'Plant / Flower 🌸', 'icon': '🌸', 'label': 'flower'},
    {'name': 'Book / Notebook 📚', 'icon': '📚', 'label': 'book'},
    {'name': 'Cup / Mug 🥤', 'icon': '🥤', 'label': 'cup'},
    {'name': 'Toy / Ball 🧸', 'icon': '🧸', 'label': 'toy'},
    {'name': 'Laptop / Screen 💻', 'icon': '💻', 'label': 'screen'},
  ];
  int _currentTargetIndex = 0;
  List<String> _foundItems = [];

  // UI state variables
  bool _isScanning = false;
  double _scannerPosition = 0.0;
  Timer? _scannerTimer;
  bool _showReward = false;
  double _rewardScale = 0.0;

  // Mock camera flow (for environments where physical camera is unavailable or blocks)
  bool _useMockCamera = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() {
          _useMockCamera = true;
          _isCameraInitialized = true;
        });
        return;
      }

      // Pick the back camera if available, otherwise first camera
      final backCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );

      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint("Camera init failed, using mock camera stream. Error: $e");
      setState(() {
        _useMockCamera = true;
        _isCameraInitialized = true;
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _audioPlayer.dispose();
    _scannerTimer?.cancel();
    super.dispose();
  }

  Future<void> _playSound(String name) async {
    try {
      final bytes = SoundSynth.generateWavBytes(name);
      await _audioPlayer.play(BytesSource(bytes));
    } catch (e) {
      debugPrint("Error playing sound: $e");
    }
  }

  void _startScan() {
    if (_isScanning || _showReward) return;

    setState(() {
      _isScanning = true;
      _scannerPosition = 0.0;
    });

    _playSound('owl'); // Play a scan whistle/alert sound

    // Animate the laser scan bar going down and up
    _scannerTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _scannerPosition += 0.04;
      });

      if (_scannerPosition >= 1.0) {
        timer.cancel();
        _processScanResult();
      }
    });
  }

  void _processScanResult() {
    setState(() {
      _isScanning = false;
    });

    // Simulate AI image recognition of the target object
    _playSound('success');

    setState(() {
      _showReward = true;
      _rewardScale = 1.0;
      final currentTarget = _huntTargets[_currentTargetIndex];
      _foundItems.add(currentTarget['name']!);
    });

    // Animate scale of success star
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        _showReward = false;
        _rewardScale = 0.0;
        if (_currentTargetIndex < _huntTargets.length - 1) {
          _currentTargetIndex++;
        } else {
          // Finished all 5! Show success or restart
          _currentTargetIndex = 0;
          _foundItems.clear();
          _playSound('success');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("🎉 Awesome job! You found all 5 items! 🎉"),
              backgroundColor: Colors.pinkAccent,
              duration: Duration(seconds: 4),
            ),
          );
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          // 1. Camera Viewfinder or Mock Stream
          Positioned.fill(
            child: _buildCameraPreview(),
          ),

          // 2. Custom Lens Overlay/Aim Target
          Center(
            child: _buildViewfinderOverlay(),
          ),

          // 3. Scan Laser Bar Animation
          if (_isScanning)
            _buildLaserBeam(),

          // 4. Instructions/Target Card (Top)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: _buildInstructionsHeader(),
          ),

          // 5. Found Progress Dots (Bottom)
          Positioned(
            bottom: 120,
            left: 20,
            right: 20,
            child: _buildProgressTracker(),
          ),

          // 6. Action Button (Bottom Center)
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Center(
              child: _buildCaptureButton(),
            ),
          ),

          // 7. Success Reward Overlay (Starburst / Chimes)
          if (_showReward)
            _buildRewardOverlay(),

          // Back Button
          Positioned(
            top: 50,
            right: 20,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white24,
              onPressed: () => Navigator.pop(context),
              child: const Icon(Icons.close, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (!_isCameraInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.amber),
      );
    }

    if (_useMockCamera) {
      // Simulate real-time camera view using dynamic landscape design
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.photo_camera, size: 80, color: Colors.white24),
            const SizedBox(height: 16),
            Text(
              "Camera Simulator Active",
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(20)),
              child: Text(
                "Point at: ${_huntTargets[_currentTargetIndex]['name']}",
                style: const TextStyle(color: Colors.amberAccent, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            )
          ],
        ),
      );
    }

    // Real Camera Stream
    final size = MediaQuery.of(context).size;
    var scale = size.aspectRatio * _cameraController!.value.aspectRatio;
    if (scale < 1) scale = 1 / scale;

    return Transform.scale(
      scale: scale,
      child: Center(
        child: CameraPreview(_cameraController!),
      ),
    );
  }

  Widget _buildViewfinderOverlay() {
    return Container(
      width: 260,
      height: 260,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.amber.withOpacity(0.6), width: 4),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Stack(
        children: [
          // Corner marks
          Positioned(
            top: 10, left: 10,
            child: Container(width: 20, height: 20, decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.amber, width: 4), left: BorderSide(color: Colors.amber, width: 4)))),
          ),
          Positioned(
            top: 10, right: 10,
            child: Container(width: 20, height: 20, decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.amber, width: 4), right: BorderSide(color: Colors.amber, width: 4)))),
          ),
          Positioned(
            bottom: 10, left: 10,
            child: Container(width: 20, height: 20, decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.amber, width: 4), left: BorderSide(color: Colors.amber, width: 4)))),
          ),
          Positioned(
            bottom: 10, right: 10,
            child: Container(width: 20, height: 20, decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.amber, width: 4), right: BorderSide(color: Colors.amber, width: 4)))),
          ),
          Center(
            child: Icon(
              Icons.center_focus_weak,
              size: 40,
              color: Colors.amber.withOpacity(0.4),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildLaserBeam() {
    final height = MediaQuery.of(context).size.height;
    return Positioned(
      top: height * _scannerPosition,
      left: 0,
      right: 0,
      height: 4,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.redAccent,
          boxShadow: [
            BoxShadow(color: Colors.red, blurRadius: 15, spreadRadius: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionsHeader() {
    final currentTarget = _huntTargets[_currentTargetIndex];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24, width: 2),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.amber,
            child: Text(currentTarget['icon']!, style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "YOUR MISSION:",
                  style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                ),
                const SizedBox(height: 4),
                Text(
                  "Find a ${currentTarget['name']}",
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressTracker() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_huntTargets.length, (index) {
        bool isFound = index < _currentTargetIndex;
        bool isCurrent = index == _currentTargetIndex;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isFound ? Colors.green : (isCurrent ? Colors.amber : Colors.white24),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white70, width: 2),
          ),
          child: Center(
            child: Text(
              isFound ? "✓" : _huntTargets[index]['icon']!,
              style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCaptureButton() {
    return GestureDetector(
      onTap: _startScan,
      child: Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          color: Colors.redAccent,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 6),
          boxShadow: const [
            BoxShadow(color: Colors.black45, blurRadius: 15, spreadRadius: 2),
          ],
        ),
        child: const Center(
          child: Icon(Icons.camera_alt, size: 36, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildRewardOverlay() {
    final currentTarget = _huntTargets[_currentTargetIndex];
    return Container(
      color: Colors.black.withOpacity(0.85),
      alignment: Alignment.center,
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 600),
        tween: Tween(begin: 0.0, end: 1.0),
        curve: Curves.elasticOut,
        builder: (context, val, child) {
          return Transform.scale(
            scale: val,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Starburst animation effect
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer glow star
                    Transform.rotate(
                      angle: val * pi * 2,
                      child: const Icon(Icons.star, size: 200, color: Colors.amber),
                    ),
                    Text(
                      currentTarget['icon']!,
                      style: const TextStyle(fontSize: 84),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  "FABULOUS!",
                  style: TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                    shadows: [Shadow(color: Colors.orange, blurRadius: 10)],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "You found the ${currentTarget['name']}!",
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                const Text(
                  "⭐ +10 Stars Reward! ⭐",
                  style: TextStyle(color: Colors.pinkAccent, fontSize: 18, fontWeight: FontWeight.bold),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
