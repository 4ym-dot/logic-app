import 'dart:math';

import '../enums/category.dart';
import '../enums/difficulty.dart';
import '../enums/quiz_mode.dart';
import '../models/question.dart';
import '../models/quiz_question_instance.dart';

class QuizEngine {
  QuizEngine({Random? random}) : _random = random ?? Random();

  static const int questionsPerSet = 5;

  final Random _random;

  List<QuizQuestionInstance> buildSet({
    required List<Question> allQuestions,
    required QuizDifficulty difficulty,
    required QuizCategory category,
    required QuizMode mode,
    Set<String> excludeQuestionIds = const <String>{},
  }) {
    final List<Question> pool = _buildPriorityPool(
      allQuestions: allQuestions,
      difficulty: difficulty,
      category: category,
      mode: mode,
      random: _random,
    );

    if (pool.isEmpty) {
      return const <QuizQuestionInstance>[];
    }

    final List<Question> selected = _pickQuestions(
      pool: pool,
      count: questionsPerSet,
      excludeQuestionIds: excludeQuestionIds,
    );

    return selected
        .map(
          (Question question) =>
              QuizQuestionInstance.fromQuestion(question, _random),
        )
        .toList(growable: false);
  }

  List<Question> _buildPriorityPool({
    required List<Question> allQuestions,
    required QuizDifficulty difficulty,
    required QuizCategory category,
    required QuizMode mode,
    required Random random,
  }) {
    switch (mode) {
      case QuizMode.random5:
        return _buildFrequencyAwareCategoryOrder(
          questions: allQuestions,
          random: random,
        );
      case QuizMode.category:
        return _buildCategoryPool(
          allQuestions: allQuestions,
          difficulty: difficulty,
          category: category == QuizCategory.mixed
              ? QuizCategory.assumption
              : category,
          random: random,
        );
      case QuizMode.mixed:
        return _buildMixedPool(
          allQuestions: allQuestions,
          difficulty: difficulty,
          random: random,
        );
      case QuizMode.endless:
        if (category == QuizCategory.mixed) {
          return _buildMixedPool(
            allQuestions: allQuestions,
            difficulty: difficulty,
            random: random,
          );
        }
        return _buildCategoryPool(
          allQuestions: allQuestions,
          difficulty: difficulty,
          category: category,
          random: random,
        );
    }
  }

  List<Question> _buildCategoryPool({
    required List<Question> allQuestions,
    required QuizDifficulty difficulty,
    required QuizCategory category,
    required Random random,
  }) {
    final List<Question> exact = _shuffleCopy(
      allQuestions
          .where(
            (Question question) =>
                question.difficulty == difficulty &&
                question.category == category,
          )
          .toList(growable: false),
      random,
    );

    final List<Question> sameCategoryAnyDifficulty = _shuffleCopy(
      allQuestions
          .where(
            (Question question) =>
                question.category == category && !exact.contains(question),
          )
          .toList(growable: false),
      random,
    );

    final List<Question> sameDifficultyAnyCategory =
        _buildFrequencyAwareCategoryOrder(
      questions: allQuestions
          .where(
            (Question question) =>
                question.difficulty == difficulty &&
                question.category != category,
          )
          .toList(growable: false),
      random: random,
    );

    final List<Question> remaining = _buildFrequencyAwareCategoryOrder(
      questions: allQuestions
          .where(
            (Question question) =>
                !exact.contains(question) &&
                !sameCategoryAnyDifficulty.contains(question) &&
                !sameDifficultyAnyCategory.contains(question),
          )
          .toList(growable: false),
      random: random,
    );

    return <Question>[
      ...exact,
      ...sameCategoryAnyDifficulty,
      ...sameDifficultyAnyCategory,
      ...remaining,
    ];
  }

  List<Question> _buildMixedPool({
    required List<Question> allQuestions,
    required QuizDifficulty difficulty,
    required Random random,
  }) {
    final List<Question> sameDifficulty = allQuestions
        .where((Question question) => question.difficulty == difficulty)
        .toList(growable: false);

    final List<Question> prioritizedBase =
        sameDifficulty.isEmpty ? allQuestions : sameDifficulty;
    final List<Question> balanced = _buildBalancedMixedOrder(
      questions: prioritizedBase,
      random: random,
    );
    final List<Question> remaining = _shuffleCopy(
      allQuestions
          .where((Question question) => !balanced.contains(question))
          .toList(growable: false),
      random,
    );

    return <Question>[
      ...balanced,
      ...remaining,
    ];
  }

  List<Question> _buildBalancedMixedOrder({
    required List<Question> questions,
    required Random random,
  }) {
    final Map<QuizCategory, List<Question>> buckets = <QuizCategory, List<Question>>{
      for (final QuizCategory category in QuizCategory.selectableValues)
        category: _shuffleCopy(
          questions
              .where((Question question) => question.category == category)
              .toList(growable: false),
          random,
        ),
    };
    final List<QuizCategory> categoryOrder = QuizCategory.selectableValues
        .where((QuizCategory category) => buckets[category]!.isNotEmpty)
        .toList(growable: false)
      ..shuffle(random);
    final List<Question> ordered = <Question>[];
    int index = 0;
    bool added = true;
    while (added) {
      added = false;
      for (final QuizCategory category in categoryOrder) {
        final List<Question> bucket = buckets[category]!;
        if (index < bucket.length) {
          ordered.add(bucket[index]);
          added = true;
        }
      }
      index++;
    }

    return ordered;
  }

  List<Question> _buildFrequencyAwareCategoryOrder({
    required List<Question> questions,
    required Random random,
  }) {
    if (questions.isEmpty) {
      return const <Question>[];
    }

    final Map<QuizCategory, List<Question>> buckets =
        <QuizCategory, List<Question>>{
      for (final QuizCategory category in QuizCategory.selectableValues)
        category: _shuffleCopy(
          questions
              .where((Question question) => question.category == category)
              .toList(growable: false),
          random,
        ),
    };
    final Map<QuizCategory, int> originalSizes = <QuizCategory, int>{
      for (final QuizCategory category in QuizCategory.selectableValues)
        category: buckets[category]!.length,
    };
    final Map<QuizCategory, int> emittedCounts = <QuizCategory, int>{
      for (final QuizCategory category in QuizCategory.selectableValues)
        category: 0,
    };

    final List<Question> ordered = <Question>[];
    while (true) {
      final List<QuizCategory> available = QuizCategory.selectableValues
          .where((QuizCategory category) => buckets[category]!.isNotEmpty)
          .toList(growable: false);
      if (available.isEmpty) {
        return ordered;
      }

      double? bestRatio;
      final List<QuizCategory> candidates = <QuizCategory>[];
      for (final QuizCategory category in available) {
        final double ratio =
            emittedCounts[category]! / originalSizes[category]!;
        if (bestRatio == null || ratio < bestRatio) {
          bestRatio = ratio;
          candidates
            ..clear()
            ..add(category);
        } else if (ratio == bestRatio) {
          candidates.add(category);
        }
      }

      candidates.shuffle(random);
      final QuizCategory chosen = candidates.first;
      ordered.add(buckets[chosen]!.removeLast());
      emittedCounts[chosen] = emittedCounts[chosen]! + 1;
    }
  }

  List<Question> _pickQuestions({
    required List<Question> pool,
    required int count,
    required Set<String> excludeQuestionIds,
  }) {
    final List<Question> fresh = pool
        .where((Question question) => !excludeQuestionIds.contains(question.id))
        .toList(growable: false);
    final List<Question> repeats = pool
        .where((Question question) => excludeQuestionIds.contains(question.id))
        .toList(growable: false);
    final List<Question> ordered = <Question>[
      ...fresh,
      ...repeats,
    ];

    if (ordered.isEmpty) {
      return const <Question>[];
    }

    final List<Question> selected = <Question>[];
    final Set<String> selectedIds = <String>{};
    for (final Question question in ordered) {
      if (selectedIds.add(question.id)) {
        selected.add(question);
      }
      if (selected.length == count) {
        return selected;
      }
    }

    int cursor = 0;
    while (selected.length < count) {
      selected.add(ordered[cursor % ordered.length]);
      cursor++;
    }
    return selected;
  }

  List<Question> _shuffleCopy(List<Question> questions, Random random) {
    final List<Question> copy = List<Question>.from(questions);
    copy.shuffle(random);
    return copy;
  }

  int scoreForAnswer({required bool isCorrect, required int combo}) {
    if (!isCorrect) {
      return 0;
    }
    return 100 + (combo >= 2 ? 20 * (combo - 1) : 0);
  }

  String gradeFor({required int correctCount}) {
    if (correctCount >= 5) {
      return 'Excellent';
    }
    if (correctCount >= 3) {
      return 'Stable';
    }
    return 'Keep Going';
  }
}
