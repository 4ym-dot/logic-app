import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:logic_shift_mvp/features/quiz/domain/enums/category.dart';
import 'package:logic_shift_mvp/features/quiz/domain/enums/difficulty.dart';
import 'package:logic_shift_mvp/features/quiz/domain/enums/quiz_mode.dart';
import 'package:logic_shift_mvp/features/quiz/domain/models/question.dart';
import 'package:logic_shift_mvp/features/quiz/domain/services/quiz_engine.dart';

void main() {
  final List<Question> questions = _buildQuestions();

  group('QuizEngine', () {
    test('shuffles choices without breaking the correct answer', () {
      final QuizEngine engine = QuizEngine(random: Random(7));

      final set = engine.buildSet(
        allQuestions: questions,
        difficulty: QuizDifficulty.easy,
        category: QuizCategory.assumption,
        mode: QuizMode.category,
      );

      expect(set, hasLength(QuizEngine.questionsPerSet));
      for (final item in set) {
        expect(
          item.choices[item.correctIndex],
          item.source.choices[item.source.correctIndex],
        );
      }
    });

    test('endless mode prioritizes unseen questions', () {
      final QuizEngine engine = QuizEngine(random: Random(99));

      final set = engine.buildSet(
        allQuestions: questions,
        difficulty: QuizDifficulty.medium,
        category: QuizCategory.mixed,
        mode: QuizMode.endless,
        excludeQuestionIds: <String>{
          'assumption-medium-0',
          'causality-medium-0',
          'condition-medium-0',
          'priority-medium-0',
        },
      );

      expect(set, hasLength(QuizEngine.questionsPerSet));
      expect(
        set.any(
          (item) => <String>{
            'assumption-medium-0',
            'causality-medium-0',
            'condition-medium-0',
            'priority-medium-0',
          }.contains(item.id),
        ),
        isFalse,
      );
    });

    test('mixed mode can include extended categories', () {
      final QuizEngine engine = QuizEngine(random: Random(11));

      final set = engine.buildSet(
        allQuestions: questions,
        difficulty: QuizDifficulty.hard,
        category: QuizCategory.mixed,
        mode: QuizMode.mixed,
      );

      expect(set, hasLength(QuizEngine.questionsPerSet));
      expect(
        set.map((item) => item.category).toSet().length,
        greaterThanOrEqualTo(3),
      );
    });

    test('random5 mode spreads across categories before clustering', () {
      final QuizEngine engine = QuizEngine(random: Random(5));

      final set = engine.buildSet(
        allQuestions: questions,
        difficulty: QuizDifficulty.easy,
        category: QuizCategory.mixed,
        mode: QuizMode.random5,
      );

      expect(set, hasLength(QuizEngine.questionsPerSet));
      expect(set.map((item) => item.category).toSet().length, 4);
    });
  });
}

List<Question> _buildQuestions() {
  const List<QuizCategory> categories = <QuizCategory>[
    QuizCategory.assumption,
    QuizCategory.causality,
    QuizCategory.condition,
    QuizCategory.priority,
  ];
  const List<QuizDifficulty> difficulties = <QuizDifficulty>[
    QuizDifficulty.easy,
    QuizDifficulty.medium,
    QuizDifficulty.hard,
  ];

  final List<Question> questions = <Question>[];
  for (final QuizCategory category in categories) {
    for (final QuizDifficulty difficulty in difficulties) {
      for (int index = 0; index < 4; index++) {
        questions.add(
          Question(
            id: '${category.name}-${difficulty.name}-$index',
            category: category,
            difficulty: difficulty,
            question: '${category.name}-${difficulty.name} question $index',
            choices: const <String>['A', 'B', 'C', 'D'],
            correctIndex: index % 4,
            explanation: const QuestionExplanation(
              summary: 'summary',
              reason: 'reason',
              point: 'point',
            ),
          ),
        );
      }
    }
  }
  return questions;
}
