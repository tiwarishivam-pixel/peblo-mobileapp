import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';
import '../widgets/buddy_character.dart';
import '../widgets/story_card.dart';
import '../widgets/quiz_card.dart';

class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _configureTts();
  }

  void _configureTts() {
    _flutterTts.setLanguage("en-US");
    _flutterTts.setSpeechRate(0.45);
    _flutterTts.setPitch(1.2);
    _flutterTts.setVolume(1.0);
  }

  Future<void> _speak() async {
    final provider = context.read<StoryProvider>();
    provider.setTtsError(null);
    provider.setPhase(AppPhase.loading);

    await Future.delayed(const Duration(milliseconds: 800));

    try {
      provider.setPhase(AppPhase.playing);
      provider.setSpeaking(true);

      _flutterTts.setCompletionHandler(() {
        provider.setSpeaking(false);
        provider.setPhase(AppPhase.quiz);
      });

      _flutterTts.setErrorHandler((msg) {
        provider.setSpeaking(false);
        provider.setTtsError("Oops! I couldn't read the story. Please try again!");
        provider.setPhase(AppPhase.idle);
      });

      await _flutterTts.speak(provider.storyText);
    } catch (e) {
      provider.setSpeaking(false);
      provider.setTtsError("Something went wrong. Please try again!");
      provider.setPhase(AppPhase.idle);
    }
  }

  void _stop() async {
    await _flutterTts.stop();
    if (mounted) {
      context.read<StoryProvider>().setSpeaking(false);
    }
  }

  String _getBuddyExpression(AppPhase phase, int wrongAttempts) {
    switch (phase) {
      case AppPhase.loading:
        return 'thinking';
      case AppPhase.success:
        return 'happy';
      case AppPhase.quiz:
        return wrongAttempts > 0 ? 'sad' : 'neutral';
      default:
        return 'neutral';
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Consumer<StoryProvider>(
      builder: (context, provider, child) {
        final phase = provider.phase;
        final showStory = phase == AppPhase.playing ||
            phase == AppPhase.quiz ||
            phase == AppPhase.success;
        final showQuiz = phase == AppPhase.quiz || phase == AppPhase.success;
        final isSuccess = phase == AppPhase.success;

        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF5F3FF), Color(0xFFFFF7ED), Color(0xFFFEF3C7)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    children: [
                      // ===== HEADER =====
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Colors.deepPurple,
                                        Colors.purple
                                      ],
                                    ),
                                  ),
                                  child: const Icon(Icons.auto_awesome,
                                      color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 10),
                                const Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Peblo',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 20,
                                        color: Colors.deepPurple,
                                      ),
                                    ),
                                    Text(
                                      'AI Story Buddy',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (phase != AppPhase.idle)
                              TextButton(
                                onPressed: () {
                                  _stop();
                                  provider.resetAll();
                                },
                                style: TextButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withOpacity(0.8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Start Over',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.04),

                      // ===== BUDDY CHARACTER =====
                      TweenAnimationBuilder<double>(
                        tween: Tween(
                            begin: 0,
                            end: phase == AppPhase.idle ? 8 : 0),
                        duration: const Duration(milliseconds: 1500),
                        curve: Curves.easeInOut,
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(0, -value),
                            child: child,
                          );
                        },
                        child: BuddyCharacter(
                          expression: _getBuddyExpression(
                              phase, provider.wrongAttempts),
                        ),
                      ),

                      SizedBox(height: screenHeight * 0.02),

                      // ===== SPEECH BUBBLE (idle only) =====
                      if (phase == AppPhase.idle)
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.deepPurple.withOpacity(0.1),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: const Column(
                                children: [
                                  Text(
                                    "Hi there! I'm your Story Buddy! 📚",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Tap the button and I\'ll read you a story!',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            CustomPaint(
                              size: const Size(16, 8),
                              painter: _BubbleTailPainter(),
                            ),
                          ],
                        ),

                      // ===== LOADING STATE =====
                      if (phase == AppPhase.loading)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.1),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.orange),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Preparing your story...',
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // ===== ERROR STATE =====
                      if (provider.ttsError != null)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 24),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Column(
                            children: [
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.error_outline,
                                      color: Colors.red, size: 16),
                                  SizedBox(width: 4),
                                  Text(
                                    'Oops!',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                provider.ttsError!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: _speak,
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.red.shade100,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Try Again',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: screenHeight * 0.03),

                      // ===== STORY CARD =====
                      if (showStory)
                        StoryCard(
                          storyText: provider.storyText,
                          isPlaying: provider.isSpeaking,
                        ),

                      if (showStory) SizedBox(height: screenHeight * 0.02),

                      // ===== READ ME A STORY BUTTON =====
                      if (phase == AppPhase.idle ||
                          (phase == AppPhase.playing && provider.isSpeaking))
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: ElevatedButton(
                            onPressed:
                                phase == AppPhase.idle ? _speak : _stop,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 8,
                              shadowColor: (phase == AppPhase.idle
                                      ? Colors.deepPurple
                                      : Colors.red)
                                  .withOpacity(0.3),
                              backgroundColor: phase == AppPhase.idle
                                  ? Colors.deepPurple
                                  : Colors.red,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  phase == AppPhase.idle
                                      ? Icons.volume_up
                                      : Icons.volume_off,
                                  color: Colors.white,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  phase == AppPhase.idle
                                      ? 'Read Me a Story'
                                      : 'Stop Reading',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      if (phase == AppPhase.idle ||
                          (phase == AppPhase.playing && provider.isSpeaking))
                        SizedBox(height: screenHeight * 0.02),

                      // ===== QUIZ CARD =====
                      if (showQuiz)
                        QuizCard(
                          quizData: provider.quizData,
                          selectedAnswer: provider.selectedAnswer,
                          isSuccess: isSuccess,
                          isShaking: provider.isShaking,
                          onAnswer: (answer) {
                            if (answer == provider.quizData.answer) {
                              HapticFeedback.heavyImpact();
                              provider.selectAnswer(answer);
                              provider.setPhase(AppPhase.success);
                            } else {
                              HapticFeedback.mediumImpact();
                              provider.triggerShake();
                              provider.selectAnswer(answer);
                              Future.delayed(
                                  const Duration(milliseconds: 600), () {
                                provider.stopShake();
                              });
                            }
                          },
                          onRetry: () {
                            provider.resetQuiz();
                            provider.setPhase(AppPhase.quiz);
                          },
                        ),

                      const SizedBox(height: 24),

                      // ===== FOOTER =====
                      const Text(
                        'Built with care for Peblo • AI Story Buddy Challenge',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Helper: Custom painter for speech bubble tail
class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}