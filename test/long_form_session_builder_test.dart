import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:logic_shift_mvp/features/quiz/domain/models/long_form_question.dart';
import 'package:logic_shift_mvp/features/quiz/domain/services/long_form_session_builder.dart';

void main() {
  test('builds a random long form session with preserved correct answers', () {
    final LongFormSessionBuilder builder =
        LongFormSessionBuilder(random: Random(7));

    final session = builder.buildSession(
      allQuestions: List<LongFormQuestion>.generate(
        8,
        (int index) => LongFormQuestion(
          id: 'LF-$index',
          title: 'Case $index',
          categoryLabel: 'カテゴリ',
          prompt: 'Prompt $index',
          choices: const <String>['A', 'B', 'C', 'D'],
          correctIndex: index % 4,
          explanationTitle: 'why',
          explanation: 'because',
        ),
      ),
    );

    expect(session, hasLength(LongFormSessionBuilder.questionsPerSession));
    expect(session.map((item) => item.id).toSet().length, session.length);
    for (final item in session) {
      expect(
        item.choices[item.correctIndex],
        item.source.choices[item.source.correctIndex],
      );
    }
  });
}
