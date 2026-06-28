import 'package:flutter/material.dart';

class BuddyCharacter extends StatelessWidget {
  final String expression; // 'neutral', 'thinking', 'happy', 'sad'

  const BuddyCharacter({super.key, required this.expression});

  @override
  Widget build(BuildContext context) {
    // Pick face based on expression
    String eyeLeft, eyeRight, mouth;
    Color glowColor;

    switch (expression) {
      case 'thinking':
        eyeLeft = '◐'; eyeRight = '●'; mouth = '○';
        glowColor = Colors.orange.shade200;
        break;
      case 'happy':
        eyeLeft = '◡'; eyeRight = '◡'; mouth = '◡';
        glowColor = Colors.green.shade200;
        break;
      case 'sad':
        eyeLeft = '◕'; eyeRight = '◕'; mouth = '﹏';
        glowColor = Colors.pink.shade200;
        break;
      default: // neutral
        eyeLeft = '●'; eyeRight = '●'; mouth = '‿';
        glowColor = Colors.deepPurple.shade200;
    }

    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9), Color(0xFF4C1D95)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: glowColor, blurRadius: 30, spreadRadius: 5),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Antenna
          Container(height: 16),
          const SizedBox(height: 4),
          // Eyes
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(eyeLeft, style: const TextStyle(fontSize: 24, color: Colors.white)),
              const SizedBox(width: 12),
              Text(eyeRight, style: const TextStyle(fontSize: 24, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 8),
          // Mouth
          Text(mouth, style: const TextStyle(fontSize: 32, color: Colors.white70)),
        ],
      ),
    );
  }
}