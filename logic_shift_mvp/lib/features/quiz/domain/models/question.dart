import '../enums/category.dart';
import '../enums/difficulty.dart';

class QuestionExplanation {
  const QuestionExplanation({
    required this.summary,
    required this.reason,
    required this.point,
  });

  final String summary;
  final String reason;
  final String point;

  factory QuestionExplanation.fromJson(Map<String, dynamic> json) {
    return QuestionExplanation(
      summary: json['summary'] as String,
      reason: json['reason'] as String,
      point: json['point'] as String,
    );
  }
}

class Question {
  const Question({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.question,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final QuizCategory category;
  final QuizDifficulty difficulty;
  final String question;
  final List<String> choices;
  final int correctIndex;
  final QuestionExplanation explanation;

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      category: QuizCategory.fromString(json['category'] as String),
      difficulty: QuizDifficulty.fromString(json['difficulty'] as String),
      question: json['question'] as String,
      choices: List<String>.from(json['choices'] as List<dynamic>),
      correctIndex: json['correctIndex'] as int,
      explanation: QuestionExplanation.fromJson(
        json['explanation'] as Map<String, dynamic>,
      ),
    );
  }
}
