import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  State<DigitalPetApp> createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  // --- Core state ---
  String petName = "Your Pet";
  int happinessLevel = 50; // 0..100
  int hungerLevel = 50; // 0..100

  // --- Undergrad Advanced Features (Pick 2) ---
  // 1) Energy Bar Widget
  // 2) Energy Level Logic
  int energyLevel = 100; // 0..100

  // --- Timers ---
  Timer? _hungerTimer;

  // Win condition tracking: Happiness > 80 for 3 minutes (180 seconds)
  int _happyStreakSeconds = 0;

  // Name input
  final TextEditingController _nameController = TextEditingController();

  // Prevent multiple dialogs / repeated triggers
  bool _gameEnded = false;

  @override
  void initState() {
    super.initState();

    // Auto-hunger timer: increase hunger every 30 seconds
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_gameEnded) return;

      setState(() {
        _increaseHunger(5);
        _applyHappinessFromHunger(); // optional: hunger affects happiness over time
        _clampAll();
      });

      _checkWinLoss();
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  // ---------- Helpers (Required: Dynamic Color + Mood Indicator) ----------

  Color _moodColor(int happiness) {
    if (happiness > 70) return Colors.green;
    if (happiness >= 30) return Colors.yellow;
    return Colors.red;
  }

  String _moodText(int happiness) {
    if (happiness > 70) return "Happy 😊";
    if (happiness >= 30) return "Neutral 😐";
    return "Unhappy 😢";
  }

  void _clampAll() {
    happinessLevel = happinessLevel.clamp(0, 100);
    hungerLevel = hungerLevel.clamp(0, 100);
    energyLevel = energyLevel.clamp(0, 100);
  }

  // ---------- Required: Name Customization ----------
  void _setPetName() {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;

    setState(() {
      petName = newName;
      _nameController.clear();
    });
  }

  // ---------- Required: Basic Actions ----------
  void _playWithPet() {
    if (_gameEnded) return;

    setState(() {
      // Playing increases happiness but costs energy and increases hunger
      happinessLevel += 10;
      energyLevel -= 15; // Advanced Feature: energy decreases during activity
      _increaseHunger(5);

      // If energy is too low, playing becomes less effective
      if (energyLevel <= 10) {
        happinessLevel -= 5; // tired pet = less happy gain
      }

      _applyHappinessFromHunger();
      _clampAll();
    });

    _checkWinLoss();
  }

  void _feedPet() {
    if (_gameEnded) return;

    setState(() {
      // Feeding reduces hunger and can slightly help energy
      hungerLevel -= 10;
      energyLevel += 5;

      _applyHappinessFromHunger();
      _clampAll();
    });

    _checkWinLoss();
  }

  // ---------- Hunger/Happiness logic ----------
  void _increaseHunger(int amount) {
    hungerLevel += amount;

    // If hunger hits 100, pet suffers
    if (hungerLevel >= 100) {
      hungerLevel = 100;
      happinessLevel -= 20;
    }
  }

  void _applyHappinessFromHunger() {
    // Simple rule from your starter logic: low hunger makes happiness drop
    if (hungerLevel < 30) {
      happinessLevel -= 20;
    } else {
      happinessLevel += 10;
    }
  }

  // ---------- Required: Win/Loss Conditions ----------
  void _checkWinLoss() {
    if (_gameEnded) return;

    // Win: Happiness > 80 for 3 minutes
    if (happinessLevel > 80) {
      _happyStreakSeconds += 30; // because timer ticks every 30 seconds
    } else {
      _happyStreakSeconds = 0;
    }

    // Loss: Hunger reaches 100 AND Happiness drops to 10
    final didLose = (hungerLevel >= 100 && happinessLevel <= 10);
    final didWin = (_happyStreakSeconds >= 180);

    if (didLose) {
      _endGame(
        title: "Game Over 😭",
        message:
            "Your pet got too hungry and became very unhappy.\n\nTry again and keep hunger under control!",
      );
    } else if (didWin) {
      _endGame(
        title: "You Win! 🎉",
        message:
            "Amazing! Your pet stayed very happy for 3 minutes.\n\nGreat job taking care of $petName!",
      );
    }
  }

  void _endGame({required String title, required String message}) {
    _gameEnded = true;
    _hungerTimer?.cancel();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetGame();
            },
            child: const Text("Restart"),
          ),
        ],
      ),
    );
  }

  void _resetGame() {
    setState(() {
      happinessLevel = 50;
      hungerLevel = 50;
      energyLevel = 100;
      _happyStreakSeconds = 0;
      _gameEnded = false;
    });

    _hungerTimer?.cancel();
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_gameEnded) return;

      setState(() {
        _increaseHunger(5);
        _applyHappinessFromHunger();
        _clampAll();
      });

      _checkWinLoss();
    });
  }

  @override
  Widget build(BuildContext context) {
    final mood = _moodText(happinessLevel);
    final moodColor = _moodColor(happinessLevel);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Digital Pet"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- Required: Name customization UI ---
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Enter pet name",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _setPetName,
                  child: const Text("Set"),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Text(
              "Name: $petName",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 10),

            // --- Required: Mood indicator text + emoji ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Mood: ",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                Text(
                  mood,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: moodColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // --- Required: Dynamic pet color change using ColorFiltered + assets ---
            Expanded(
              child: Center(
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(moodColor, BlendMode.modulate),
                  child: Image.asset(
                    "assets/pet_image.png",
                    width: 220,
                    height: 220,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            // --- Levels ---
            Text("Happiness: $happinessLevel",
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: happinessLevel / 100,
              minHeight: 10,
            ),
            const SizedBox(height: 12),

            Text("Hunger: $hungerLevel", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: hungerLevel / 100,
              minHeight: 10,
            ),
            const SizedBox(height: 12),

            // --- Advanced Feature #1: Energy Bar Widget ---
            Text("Energy: $energyLevel", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: energyLevel / 100,
              minHeight: 10,
            ),

            const SizedBox(height: 18),

            // --- Action buttons ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _playWithPet,
                  child: const Text("Play"),
                ),
                ElevatedButton(
                  onPressed: _feedPet,
                  child: const Text("Feed"),
                ),
                OutlinedButton(
                  onPressed: _resetGame,
                  child: const Text("Reset"),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Win tracking display (optional but helpful for demo)
            Text(
              "Win progress (Happy > 80): ${(_happyStreakSeconds / 60).toStringAsFixed(1)} / 3.0 min",
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}