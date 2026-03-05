import 'dart:math';

import 'long_form_question.dart';

class LongFormQuestionInstance {
  const LongFormQuestionInstance({
    required this.id,
    required this.title,
    required this.categoryLabel,
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    required this.explanationTitle,
    required this.explanation,
    required this.source,
  });

  final String id;
  final String title;
  final String categoryLabel;
  final String prompt;
  final List<String> choices;
  final int correctIndex;
  final String explanationTitle;
  final String explanation;
  final LongFormQuestion source;

  factory LongFormQuestionInstance.fromQuestion(
    LongFormQuestion question,
    Random random,
  ) {
    final List<int> order = List<int>.generate(
      question.choices.length,
      (int index) => index,
    )..shuffle(random);
    final List<String> shuffledChoices = order
        .map((int index) => question.choices[index])
        .toList(growable: false);

    return LongFormQuestionInstance(
      id: question.id,
      title: question.title,
      categoryLabel: question.categoryLabel,
      prompt: question.prompt,
      choices: shuffledChoices,
      correctIndex: order.indexOf(question.correctIndex),
      explanationTitle: question.explanationTitle,
      explanation: question.explanation,
      source: question,
    );
  }

  bool isCorrect(int selectedIndex) => selectedIndex == correctIndex;
}
