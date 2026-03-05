import 'dart:math';

import '../models/long_form_question.dart';
import '../models/long_form_question_instance.dart';

class LongFormSessionBuilder {
  LongFormSessionBuilder({Random? random}) : _random = random ?? Random();

  static const int questionsPerSession = 5;

  final Random _random;

  List<LongFormQuestionInstance> buildSession({
    required List<LongFormQuestion> allQuestions,
  }) {
    if (allQuestions.isEmpty) {
      return const <LongFormQuestionInstance>[];
    }

    final List<LongFormQuestion> shuffledQuestions =
        List<LongFormQuestion>.from(allQuestions)..shuffle(_random);
    final int sessionSize = shuffledQuestions.length < questionsPerSession
        ? shuffledQuestions.length
        : questionsPerSession;

    return shuffledQuestions
        .take(sessionSize)
        .map(
          (LongFormQuestion question) =>
              LongFormQuestionInstance.fromQuestion(question, _random),
        )
        .toList(growable: false);
  }
}
