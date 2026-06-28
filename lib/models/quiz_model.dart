// This mirrors the JSON from the backend
class QuizData {
  final String question;
  final List<String> options;
  final String answer;

  QuizData({
    required this.question,
    required this.options,
    required this.answer,
  });

  factory QuizData.fromJson(Map<String, dynamic> json) {
    return QuizData(
      question: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      answer: json['answer'] as String,
    );
  }
}