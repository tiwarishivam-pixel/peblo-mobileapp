import 'package:flutter/foundation.dart';
import '../models/quiz_model.dart';

enum AppPhase { idle, loading, playing, quiz, success }

class StoryProvider extends ChangeNotifier {
  // ===== PHASE =====
  AppPhase _phase = AppPhase.idle;
  AppPhase get phase => _phase;
  void setPhase(AppPhase p) {
    _phase = p;
    notifyListeners();
  }

  // ===== STORY =====
  final String storyText =
      "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...";
  bool _isSpeaking = false;
  bool get isSpeaking => _isSpeaking;
  void setSpeaking(bool val) {
    _isSpeaking = val;
    notifyListeners();
  }

  // ===== TTS ERROR =====
  String? _ttsError;
  String? get ttsError => _ttsError;
  void setTtsError(String? err) {
    _ttsError = err;
    notifyListeners();
  }

  // ===== QUIZ (data-driven) =====
  // This JSON would normally come from your backend
  final QuizData quizData = QuizData.fromJson({
    "question": "What colour was Pip the Robot's lost gear?",
    "options": ["Red", "Green", "Blue", "Yellow"],
    "answer": "Blue",
  });

  String? _selectedAnswer;
  String? get selectedAnswer => _selectedAnswer;
  int _wrongAttempts = 0;
  int get wrongAttempts => _wrongAttempts;

  void selectAnswer(String answer) {
    _selectedAnswer = answer;
    _wrongAttempts++;
    notifyListeners();
  }

  // ===== ANIMATION STATES =====
  bool _isShaking = false;
  bool get isShaking => _isShaking;
  void triggerShake() {
    _isShaking = true;
    notifyListeners();
  }
  void stopShake() {
    _isShaking = false;
    notifyListeners();
  }

  // ===== RESET =====
  void resetQuiz() {
    _selectedAnswer = null;
    _wrongAttempts = 0;
    _isShaking = false;
    notifyListeners();
  }

  void resetAll() {
    _phase = AppPhase.idle;
    _ttsError = null;
    _isSpeaking = false;
    _selectedAnswer = null;
    _wrongAttempts = 0;
    _isShaking = false;
    notifyListeners();
  }
}