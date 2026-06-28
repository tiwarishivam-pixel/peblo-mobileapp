import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:confetti/confetti.dart';
import '../models/quiz_model.dart';

class QuizCard extends StatefulWidget {
  final QuizData quizData;
  final String? selectedAnswer;
  final bool isSuccess;
  final bool isShaking;
  final void Function(String) onAnswer;
  final VoidCallback onRetry;

  const QuizCard({
    super.key,
    required this.quizData,
    this.selectedAnswer,
    this.isSuccess = false,
    this.isShaking = false,
    required this.onAnswer,
    required this.onRetry,
  });

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late ConfettiController _confettiController;

  final List<List<Color>> optionColors = [
    [Colors.purple.shade100, Colors.deepPurple.shade200],
    [Colors.orange.shade100, Colors.amber.shade200],
    [Colors.green.shade100, Colors.teal.shade200],
    [Colors.pink.shade100, Colors.pink.shade300],
    [Colors.cyan.shade100, Colors.blue.shade200],
  ];

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void didUpdateWidget(covariant QuizCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Fire confetti when isSuccess turns true
    if (!oldWidget.isSuccess && widget.isSuccess) {
      _confettiController.play();
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  /// Create a path for confetti to fall from top of the card
  Path _drawPath(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.6)
      ..close();
    return path;
  }

  void _handleAnswer(String answer) {
    if (widget.isSuccess) return;
    HapticFeedback.mediumImpact();
    widget.onAnswer(answer);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AnimatedBuilder(
          animation: _shakeController,
          builder: (context, child) {
            double shakeOffset = 0;
            if (widget.isShaking) {
              final val = _shakeController.value;
              if (val < 0.125)
                shakeOffset = -12;
              else if (val < 0.25)
                shakeOffset = 12;
              else if (val < 0.375)
                shakeOffset = -8;
              else if (val < 0.5)
                shakeOffset = 8;
              else if (val < 0.625)
                shakeOffset = -4;
              else if (val < 0.75)
                shakeOffset = 4;
              else
                shakeOffset = 0;
            }
            return Transform.translate(
              offset: Offset(shakeOffset, 0),
              child: child,
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: widget.isSuccess
                  ? Colors.green.shade50
                  : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: widget.isSuccess
                    ? Colors.green.shade200
                    : Colors.orange.shade200,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (widget.isSuccess ? Colors.green : Colors.orange)
                      .shade100,
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== QUESTION HEADER =====
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: widget.isSuccess
                              ? [Colors.green, Colors.teal]
                              : [Colors.orange, Colors.amber],
                        ),
                      ),
                      child: Icon(
                        widget.isSuccess
                            ? Icons.check_circle
                            : Icons.help_outline,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'QUIZ TIME',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.quizData.question,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ===== DATA-DRIVEN OPTIONS =====
                ...List.generate(widget.quizData.options.length, (index) {
                  final option = widget.quizData.options[index];
                  final colors = optionColors[index % optionColors.length];
                  final isSelected = widget.selectedAnswer == option;
                  final isCorrect = option == widget.quizData.answer;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.isSuccess
                            ? null
                            : () => _handleAnswer(option),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isSelected && !widget.isSuccess
                                  ? [Colors.red.shade100, Colors.red.shade200]
                                  : colors,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected && !widget.isSuccess
                                  ? Colors.red
                                  : isCorrect && widget.isSuccess
                                  ? Colors.green
                                  : colors.last.withOpacity(0.5),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected && !widget.isSuccess
                                      ? Colors.red
                                      : isCorrect && widget.isSuccess
                                      ? Colors.green
                                      : Colors.white.withOpacity(0.6),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  String.fromCharCode(65 + index),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color:
                                        (isSelected && !widget.isSuccess) ||
                                            (isCorrect && widget.isSuccess)
                                        ? Colors.white
                                        : Colors.grey,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  option,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                              ),
                              if (isSelected && !widget.isSuccess)
                                const Icon(
                                  Icons.cancel,
                                  color: Colors.red,
                                  size: 20,
                                ),
                              if (isCorrect && widget.isSuccess)
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),

                // ===== WRONG ANSWER FEEDBACK =====
                if (widget.selectedAnswer != null &&
                    widget.selectedAnswer != widget.quizData.answer &&
                    !widget.isSuccess)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Icon(Icons.cancel, color: Colors.red, size: 16),
                        SizedBox(width: 6),
                        Text(
                          "Oops! That's not right. Try again!",
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                // ===== SUCCESS MESSAGE =====
                if (widget.isSuccess)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      children: [
                        const Flexible(
                          child: Text('🎉', style: TextStyle(fontSize: 24)),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Amazing! You got it right!',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                "Pip found his shiny blue gear!",
                                style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Flexible(
                          child: TextButton(
                            onPressed: () {
                              _confettiController.stop();
                              widget.onRetry();
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.green.shade200,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            child: const Text(
                              'Again',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),

        // ===== CONFETTI LAYER =====
        // Fires from top-left
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: -pi / 3,
            blastDirectionality: BlastDirectionality.explosive,
            maxBlastForce: 20,
            minBlastForce: 8,
            emissionFrequency: 0.05,
            numberOfParticles: 30,
            gravity: 0.4,
            colors: const [
              Colors.deepPurple,
              Colors.orange,
              Colors.green,
              Colors.yellow,
              Colors.pink,
              Colors.blue,
            ],
            shouldLoop: false,
          ),
        ),

        // Fires from top-right
        Align(
          alignment: Alignment.topRight,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: -2 * pi / 3,
            blastDirectionality: BlastDirectionality.explosive,
            maxBlastForce: 20,
            minBlastForce: 8,
            emissionFrequency: 0.05,
            numberOfParticles: 30,
            gravity: 0.4,
            colors: const [
              Colors.deepPurple,
              Colors.orange,
              Colors.green,
              Colors.yellow,
              Colors.pink,
              Colors.blue,
            ],
            shouldLoop: false,
          ),
        ),
      ],
    );
  }
}
