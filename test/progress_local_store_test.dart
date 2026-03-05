import 'package:flutter_test/flutter_test.dart';
import 'package:logic_shift_mvp/features/quiz/data/sources/progress_local_store.dart';
import 'package:logic_shift_mvp/features/quiz/domain/models/long_form_result.dart';
import 'package:logic_shift_mvp/features/quiz/domain/models/quiz_result.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ProgressLocalStore', () {
    test('keeps same-day streak flat and resumes next day', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final ProgressLocalStore dayOneStore = ProgressLocalStore(
        nowProvider: () => DateTime(2026, 3, 4, 9),
      );

      final QuizResult firstResult = QuizResult(
        totalAnswered: 5,
        totalCorrect: 3,
        totalScore: 340,
        maxCombo: 2,
      );

      final ProgressData first = await dayOneStore.applyQuizResult(firstResult);
      expect(first.streakDays, 1);
      expect(first.sessionCount, 1);
      expect(first.accuracy, closeTo(0.6, 0.0001));
      expect(first.lastPlayedDate, '2026-03-04');

      final ProgressData sameDay = await dayOneStore.applyQuizResult(
        const QuizResult(
          totalAnswered: 5,
          totalCorrect: 5,
          totalScore: 580,
          maxCombo: 5,
        ),
      );

      expect(sameDay.streakDays, 1);
      expect(sameDay.sessionCount, 2);

      final ProgressLocalStore nextDayStore = ProgressLocalStore(
        nowProvider: () => DateTime(2026, 3, 5, 8),
      );
      final ProgressData nextDay = await nextDayStore.applyQuizResult(
        const QuizResult(
          totalAnswered: 5,
          totalCorrect: 4,
          totalScore: 440,
          maxCombo: 3,
        ),
      );

      expect(nextDay.streakDays, 2);
      expect(nextDay.lastPlayedDate, '2026-03-05');

      final ProgressLocalStore skippedDayStore = ProgressLocalStore(
        nowProvider: () => DateTime(2026, 3, 7, 8),
      );
      final ProgressData skippedDay = await skippedDayStore.applyQuizResult(
        const QuizResult(
          totalAnswered: 5,
          totalCorrect: 2,
          totalScore: 220,
          maxCombo: 1,
        ),
      );

      expect(skippedDay.streakDays, 1);
      expect(skippedDay.sessionCount, 4);
    });

    test('stores long form challenge progress separately', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final ProgressLocalStore store = ProgressLocalStore(
        nowProvider: () => DateTime(2026, 3, 4, 12),
      );

      final ProgressData updated = await store.applyLongFormResult(
        const LongFormResult(
          totalAnswered: 3,
          totalCorrect: 2,
        ),
      );

      expect(updated.longFormSessionCount, 1);
      expect(updated.longFormAnswered, 3);
      expect(updated.longFormCorrect, 2);
      expect(updated.longFormAccuracy, closeTo(2 / 3, 0.0001));
      expect(updated.streakDays, 1);
      expect(updated.sessionCount, 0);
    });
  });
}
