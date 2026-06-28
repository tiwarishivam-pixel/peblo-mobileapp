import 'package:flutter/material.dart';

class StoryCard extends StatelessWidget {
  final String storyText;
  final bool isPlaying;

  const StoryCard({super.key, required this.storyText, required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.deepPurple.shade100, width: 2),
        boxShadow: [
          BoxShadow(color: Colors.deepPurple.shade100, blurRadius: 20, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [Colors.deepPurple, Colors.purple]),
                ),
                child: const Icon(Icons.menu_book, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              const Text('Story Time', style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
                fontSize: 13,
                letterSpacing: 1,
              )),
              if (isPlaying) ...[
                const SizedBox(width: 8),
                Container(
                  width: 8, height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: Colors.green,
                  ),
                ),
                const SizedBox(width: 4),
                const Text('Reading', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(storyText, style: const TextStyle(
            fontSize: 16, height: 1.7, color: Colors.grey, fontWeight: FontWeight.w500,
          )),
        ],
      ),
    );
  }
}