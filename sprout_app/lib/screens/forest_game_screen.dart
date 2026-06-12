import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../utils/sound_synth.dart';

class ForestGameScreen extends StatefulWidget {
  const ForestGameScreen({super.key});

  @override
  State<ForestGameScreen> createState() => _ForestGameScreenState();
}

class _ForestGameScreenState extends State<ForestGameScreen> with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  // Animation controllers for animal taps
  late AnimationController _owlController;
  late AnimationController _frogController;
  late AnimationController _squirrelController;
  late AnimationController _flowerController;

  // Sunset mode state variables
  bool _isSunset = false;
  double _sunsetProgress = 0.0; // 0.0 = Day, 1.0 = Night
  Timer? _sunsetTimer;
  int _secondsLeft = 10; // 10 seconds for the demo, normally 300 (5 mins)
  bool _timerActive = false;
  bool _parentalGateOpen = false;

  final TextEditingController _gateAnswerController = TextEditingController();
  int _gateNum1 = 0;
  int _gateNum2 = 0;

  @override
  void initState() {
    super.initState();
    _owlController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _frogController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _squirrelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _flowerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    
    // Start sunset timer countdown
    _startTimer();
  }

  @override
  void dispose() {
    _owlController.dispose();
    _frogController.dispose();
    _squirrelController.dispose();
    _flowerController.dispose();
    _audioPlayer.dispose();
    _sunsetTimer?.cancel();
    _gateAnswerController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timerActive = true;
    _sunsetTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 0) {
        setState(() {
          _secondsLeft--;
        });
      } else {
        timer.cancel();
        _triggerSunset();
      }
    });
  }

  void _triggerSunset() {
    setState(() {
      _isSunset = true;
      _timerActive = false;
    });

    // Animate the background sky change to sunset then night
    Future.delayed(const Duration(milliseconds: 100), () {
      _playSound('sunset');
      _animateSky();
    });
  }

  void _animateSky() {
    // Smooth transition simulation
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_sunsetProgress < 1.0) {
        setState(() {
          _sunsetProgress += 0.05;
        });
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _playSound(String name) async {
    try {
      final bytes = SoundSynth.generateWavBytes(name);
      await _audioPlayer.play(BytesSource(bytes));
    } catch (e) {
      debugPrint("Error playing sound: $e");
    }
  }

  void _animateAnimal(AnimationController controller) {
    if (controller.isAnimating) return;
    controller.forward().then((value) => controller.reverse());
  }

  void _showParentalGate() {
    // Create random addition question for parents
    _gateNum1 = 3 + (DateTime.now().millisecond % 6);
    _gateNum2 = 2 + (DateTime.now().second % 7);
    _gateAnswerController.clear();
    setState(() {
      _parentalGateOpen = true;
    });
  }

  void _verifyParentalGate() {
    final answer = int.tryParse(_gateAnswerController.text);
    if (answer == (_gateNum1 + _gateNum2)) {
      setState(() {
        _parentalGateOpen = false;
        _isSunset = false;
        _sunsetProgress = 0.0;
        _secondsLeft = 15; // Reset timer for another 15s demo loop
      });
      _startTimer();
      _playSound('success');
    } else {
      // Shake screen or show error
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Oops, try again, grown-up!"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Gradient changes based on sunset progress
    // Day Sky: Blue -> Deep blue
    // Sunset: Purple -> Orange -> Warm Yellow
    // Night: Midnight Blue -> Purple-Black
    final daySky = [const Color(0xFF56CCF2), const Color(0xFF2F80ED)];
    final sunsetSky = [const Color(0xFFF2994A), const Color(0xFFF2C94C)];
    final nightSky = [const Color(0xFF0F2027), const Color(0xFF203A43), const Color(0xFF2C5364)];

    List<Color> skyGradient;
    if (_sunsetProgress < 0.5) {
      skyGradient = [
        Color.lerp(daySky[0], sunsetSky[0], _sunsetProgress * 2)!,
        Color.lerp(daySky[1], sunsetSky[1], _sunsetProgress * 2)!,
      ];
    } else {
      skyGradient = [
        Color.lerp(sunsetSky[0], nightSky[0], (_sunsetProgress - 0.5) * 2)!,
        Color.lerp(sunsetSky[1], nightSky[1], (_sunsetProgress - 0.5) * 2)!,
      ];
    }

    return Scaffold(
      body: Stack(
        children: [
          // 1. Dynamic Sky Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: skyGradient,
              ),
            ),
          ),

          // Sun / Moon / Clouds
          _buildSkyElements(),

          // Forest Ground and Trees
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.45,
            child: _buildForestGround(),
          ),

          // Soundboard Animals & Flowers
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildFrog(),
                _buildSquirrel(),
                _buildOwl(),
                _buildFlower(),
              ],
            ),
          ),

          // Lullaby HUD / Sunset Notice
          if (_timerActive)
            Positioned(
              top: 40,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Garden closes in: ${_secondsLeft}s",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),

          // 2. Sleep overlay & message when night hits
          if (_sunsetProgress > 0.8)
            _buildSleepyOverlay(),

          // 3. Parental Gate Modal
          if (_parentalGateOpen)
            _buildParentalGate(),

          // Back Button
          Positioned(
            top: 40,
            right: 20,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white.withAlpha(200),
              onPressed: () => Navigator.pop(context),
              child: const Icon(Icons.arrow_back, color: Colors.blueGrey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkyElements() {
    double sunY = _isSunset ? 120.0 + (300.0 * _sunsetProgress) : 60.0;
    double moonY = _isSunset ? 180.0 - (120.0 * _sunsetProgress) : 180.0;
    double cloudOffset = 30.0 * _sunsetProgress;

    return Stack(
      children: [
        // Sun
        AnimatedPositioned(
          duration: const Duration(seconds: 1),
          top: sunY,
          left: 40,
          child: Opacity(
            opacity: (1.0 - _sunsetProgress).clamp(0.0, 1.0),
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Colors.amberAccent,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.orange, blurRadius: 30, spreadRadius: 10)],
              ),
              child: Center(
                child: Text("😊", style: TextStyle(fontSize: 48)),
              ),
            ),
          ),
        ),

        // Moon
        if (_isSunset)
          AnimatedPositioned(
            duration: const Duration(seconds: 1),
            top: moonY,
            right: 50,
            child: Opacity(
              opacity: _sunsetProgress.clamp(0.0, 1.0),
              child: Container(
                width: 70,
                height: 70,
                decoration: const BoxDecoration(
                  color: Colors.white70,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.blueAccent, blurRadius: 20)],
                ),
                child: const Center(
                  child: Text("😴", style: TextStyle(fontSize: 40)),
                ),
              ),
            ),
          ),

        // Clouds wiggling
        Positioned(
          top: 80 + cloudOffset,
          left: 200,
          child: Opacity(
            opacity: (0.9 - (_sunsetProgress * 0.4)).clamp(0.1, 0.9),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(220),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text("☁️", style: TextStyle(fontSize: 32)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForestGround() {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // Tree backgrounds
        Positioned(
          left: -40,
          bottom: 20,
          child: Icon(Icons.park, size: 240, color: Colors.green.shade900.withAlpha(150)),
        ),
        Positioned(
          right: -40,
          bottom: 40,
          child: Icon(Icons.park, size: 220, color: Colors.green.shade900.withAlpha(120)),
        ),
        
        // Ground Hill 1
        Positioned(
          bottom: -50,
          left: -100,
          right: -100,
          height: 180,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.green.shade800,
              borderRadius: const BorderRadius.vertical(top: Radius.elliptical(500, 150)),
            ),
          ),
        ),

        // Ground Hill 2 (Top Layer)
        Positioned(
          bottom: -50,
          left: -50,
          right: -50,
          height: 140,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              borderRadius: const BorderRadius.vertical(top: Radius.elliptical(500, 130)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFrog() {
    return GestureDetector(
      onTap: () {
        if (_isSunset) return;
        _playSound('frog');
        _animateAnimal(_frogController);
      },
      child: AnimatedBuilder(
        animation: _frogController,
        builder: (context, child) {
          // Hop animation: Translate upward and scale
          double hop = -30 * sin(_frogController.value * pi);
          double stretch = 1.0 + 0.15 * sin(_frogController.value * pi * 2);
          return Transform.translate(
            offset: Offset(0, hop),
            child: Transform.scale(
              scaleY: stretch,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.green.shade400,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.green.shade900, width: 4),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                    ),
                    child: Center(
                      child: Text(_isSunset ? "💤" : "🐸", style: const TextStyle(fontSize: 42)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text("Ribbit", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSquirrel() {
    return GestureDetector(
      onTap: () {
        if (_isSunset) return;
        _playSound('squirrel');
        _animateAnimal(_squirrelController);
      },
      child: AnimatedBuilder(
        animation: _squirrelController,
        builder: (context, child) {
          // Wobble/shake animation
          double angle = 0.2 * sin(_squirrelController.value * pi * 4);
          return Transform.rotate(
            angle: angle,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.orange.shade400,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.orange.shade900, width: 4),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                  ),
                  child: Center(
                    child: Text(_isSunset ? "💤" : "🐿️", style: const TextStyle(fontSize: 42)),
                  ),
                ),
                const SizedBox(height: 4),
                const Text("Chirp", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOwl() {
    return GestureDetector(
      onTap: () {
        if (_isSunset) return;
        _playSound('owl');
        _animateAnimal(_owlController);
      },
      child: AnimatedBuilder(
        animation: _owlController,
        builder: (context, child) {
          // Spin and stretch animation
          double rotation = _owlController.value * pi * 2;
          return Transform.rotate(
            angle: rotation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.brown.shade400,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.brown.shade900, width: 4),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                  ),
                  child: Center(
                    child: Text(_isSunset ? "💤" : "🦉", style: const TextStyle(fontSize: 42)),
                  ),
                ),
                const SizedBox(height: 4),
                const Text("Hoot", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFlower() {
    return GestureDetector(
      onTap: () {
        if (_isSunset) return;
        _playSound('success');
        _animateAnimal(_flowerController);
      },
      child: AnimatedBuilder(
        animation: _flowerController,
        builder: (context, child) {
          // Pulse scale animation
          double scale = 1.0 + 0.25 * sin(_flowerController.value * pi);
          return Transform.scale(
            scale: scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.pinkAccent,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.red.shade900, width: 4),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                  ),
                  child: const Center(
                    child: Text("🌸", style: TextStyle(fontSize: 38)),
                  ),
                ),
                const SizedBox(height: 4),
                const Text("Giggle", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSleepyOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.4 * _sunsetProgress),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(200),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "💤 Goodnight, Garden! 💤",
                style: TextStyle(
                  color: Colors.amberAccent,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "All the animals have gone to sleep.\nIt's time to rest our eyes too!",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 18, height: 1.4),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: _showParentalGate,
                child: const Text("Grown-ups: Wake Up Garden", style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParentalGate() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(30),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.grey.shade900,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                children: [
                  Icon(Icons.lock, color: Colors.orangeAccent),
                  SizedBox(width: 8),
                  Text(
                    "Parental Gate",
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                "Please solve the math equation below to unlock the app for your child.",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 20),
              Text(
                "$_gateNum1 + $_gateNum2 = ?",
                style: const TextStyle(color: Colors.amberAccent, fontSize: 36, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _gateAnswerController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 24),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white10,
                  hintText: "Your answer",
                  hintStyle: const TextStyle(color: Colors.white30),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _parentalGateOpen = false;
                      });
                    },
                    child: const Text("Cancel", style: TextStyle(color: Colors.white54, fontSize: 16)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    onPressed: _verifyParentalGate,
                    child: const Text("Unlock", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
