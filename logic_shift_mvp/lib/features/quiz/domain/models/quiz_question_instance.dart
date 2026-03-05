import 'dart:math';

import '../enums/category.dart';
import '../enums/difficulty.dart';
import 'question.dart';

class QuizQuestionInstance {
  const QuizQuestionInstance({
    required this.source,
    required this.choices,
    required this.correctIndex,
  });

  final Question source;
  final List<String> choices;
  final int correctIndex;

  String get id => source.id;
  QuizCategory get category => source.category;
  QuizDifficulty get difficulty => source.difficulty;
  String get prompt => source.question;
  QuestionExplanation get explanation => source.explanation;
  String get correctChoice => choices[correctIndex];
  String get correctChoiceLabel => String.fromCharCode(65 + correctIndex);

  bool isCorrect(int selectedIndex) => selectedIndex == correctIndex;

  factory QuizQuestionInstance.fromQuestion(Question question, Random random) {
    final List<int> order = List<int>.generate(
      question.choices.length,
      (int index) => index,
    )..shuffle(random);

    return QuizQuestionInstance(
      source: question,
      choices: order
          .map((int index) => question.choices[index])
          .toList(growable: false),
      correctIndex: order.indexOf(question.correctIndex),
    );
  }
}
