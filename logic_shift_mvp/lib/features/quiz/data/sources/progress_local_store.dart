import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/long_form_result.dart';
import '../../domain/models/quiz_result.dart';

class ProgressData {
  const ProgressData({
    required this.totalScore,
    required this.totalAnswered,
    required this.totalCorrect,
    required this.accuracy,
    required this.maxCombo,
    required this.sessionCount,
    required this.streakDays,
    required this.lastPlayedDate,
    required this.longFormSessionCount,
    required this.longFormAnswered,
    required this.longFormCorrect,
  });

  final int totalScore;
  final int totalAnswered;
  final int totalCorrect;
  final double accuracy;
  final int maxCombo;
  final int sessionCount;
  final int streakDays;
  final String? lastPlayedDate;
  final int longFormSessionCount;
  final int longFormAnswered;
  final int longFormCorrect;

  double get longFormAccuracy =>
      longFormAnswered == 0 ? 0 : longFormCorrect / longFormAnswered;
}

class ProgressLocalStore {
  ProgressLocalStore({DateTime Function()? nowProvider})
      : _nowProvider = nowProvider ?? DateTime.now;

  static const String _totalScoreKey = 'progress.totalScore';
  static const String _totalAnsweredKey = 'progress.totalAnswered';
  static const String _totalCorrectKey = 'progress.totalCorrect';
  static const String _accuracyKey = 'progress.accuracy';
  static const String _maxComboKey = 'progress.maxCombo';
  static const String _sessionCountKey = 'progress.sessionCount';
  static const String _streakDaysKey = 'progress.streakDays';
  static const String _lastPlayedDateKey = 'progress.lastPlayedDate';
  static const String _longFormSessionCountKey = 'progress.longFormSessionCount';
  static const String _longFormAnsweredKey = 'progress.longFormAnswered';
  static const String _longFormCorrectKey = 'progress.longFormCorrect';
  static const String _legacyIncorrectQuestionIdsKey =
      'progress.recentIncorrectQuestionIds';

  static const String _legacyPlaySessionsKey = 'progress.playSessions';
  static const String _legacyLastPlayedIsoKey = 'progress.lastPlayedIso';

  final DateTime Function() _nowProvider;

  Future<ProgressData> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int totalAnswered = prefs.getInt(_totalAnsweredKey) ?? 0;
    final int totalCorrect = prefs.getInt(_totalCorrectKey) ?? 0;
    final double accuracy =
        prefs.getDouble(_accuracyKey) ?? _deriveAccuracy(totalAnswered, totalCorrect);

    return ProgressData(
      totalScore: prefs.getInt(_totalScoreKey) ?? 0,
      totalAnswered: totalAnswered,
      totalCorrect: totalCorrect,
      accuracy: accuracy,
      maxCombo: prefs.getInt(_maxComboKey) ?? 0,
      sessionCount: prefs.getInt(_sessionCountKey) ??
          prefs.getInt(_legacyPlaySessionsKey) ??
          0,
      streakDays: prefs.getInt(_streakDaysKey) ?? 0,
      lastPlayedDate: _normalizeDateString(
        prefs.getString(_lastPlayedDateKey) ??
            prefs.getString(_legacyLastPlayedIsoKey),
      ),
      longFormSessionCount: prefs.getInt(_longFormSessionCountKey) ?? 0,
      longFormAnswered: prefs.getInt(_longFormAnsweredKey) ?? 0,
      longFormCorrect: prefs.getInt(_longFormCorrectKey) ?? 0,
    );
  }

  Future<ProgressData> applyQuizResult(QuizResult result) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProgressData current = await load();

    final DateTime now = _nowProvider();
    final String today = _dateOnly(now);

    final int nextStreak = _nextStreakDays(
      currentStreak: current.streakDays,
      previousDate: current.lastPlayedDate,
      now: now,
    );

    final int updatedTotalAnswered = current.totalAnswered + result.totalAnswered;
    final int updatedTotalCorrect = current.totalCorrect + result.totalCorrect;

    final ProgressData updated = ProgressData(
      totalScore: current.totalScore + result.totalScore,
      totalAnswered: updatedTotalAnswered,
      totalCorrect: updatedTotalCorrect,
      accuracy: _deriveAccuracy(updatedTotalAnswered, updatedTotalCorrect),
      maxCombo: result.maxCombo > current.maxCombo ? result.maxCombo : current.maxCombo,
      sessionCount: current.sessionCount + 1,
      streakDays: nextStreak,
      lastPlayedDate: today,
      longFormSessionCount: current.longFormSessionCount,
      longFormAnswered: current.longFormAnswered,
      longFormCorrect: current.longFormCorrect,
    );

    await prefs.setInt(_totalScoreKey, updated.totalScore);
    await prefs.setInt(_totalAnsweredKey, updated.totalAnswered);
    await prefs.setInt(_totalCorrectKey, updated.totalCorrect);
    await prefs.setDouble(_accuracyKey, updated.accuracy);
    await prefs.setInt(_maxComboKey, updated.maxCombo);
    await prefs.setInt(_sessionCountKey, updated.sessionCount);
    await prefs.setInt(_streakDaysKey, updated.streakDays);
    await prefs.setString(_lastPlayedDateKey, updated.lastPlayedDate!);
    await prefs.remove(_legacyIncorrectQuestionIdsKey);
    await prefs.setInt(_longFormSessionCountKey, updated.longFormSessionCount);
    await prefs.setInt(_longFormAnsweredKey, updated.longFormAnswered);
    await prefs.setInt(_longFormCorrectKey, updated.longFormCorrect);

    return updated;
  }

  Future<ProgressData> applyLongFormResult(LongFormResult result) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProgressData current = await load();
    final DateTime now = _nowProvider();
    final String today = _dateOnly(now);

    final ProgressData updated = ProgressData(
      totalScore: current.totalScore,
      totalAnswered: current.totalAnswered,
      totalCorrect: current.totalCorrect,
      accuracy: current.accuracy,
      maxCombo: current.maxCombo,
      sessionCount: current.sessionCount,
      streakDays: _nextStreakDays(
        currentStreak: current.streakDays,
        previousDate: current.lastPlayedDate,
        now: now,
      ),
      lastPlayedDate: today,
      longFormSessionCount: current.longFormSessionCount + 1,
      longFormAnswered: current.longFormAnswered + result.totalAnswered,
      longFormCorrect: current.longFormCorrect + result.totalCorrect,
    );

    await prefs.setInt(_streakDaysKey, updated.streakDays);
    await prefs.setString(_lastPlayedDateKey, updated.lastPlayedDate!);
    await prefs.remove(_legacyIncorrectQuestionIdsKey);
    await prefs.setInt(_longFormSessionCountKey, updated.longFormSessionCount);
    await prefs.setInt(_longFormAnsweredKey, updated.longFormAnswered);
    await prefs.setInt(_longFormCorrectKey, updated.longFormCorrect);

    return updated;
  }

  double _deriveAccuracy(int totalAnswered, int totalCorrect) {
    if (totalAnswered == 0) {
      return 0;
    }
    return totalCorrect / totalAnswered;
  }

  String _dateOnly(DateTime date) {
    final String year = date.year.toString().padLeft(4, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String? _normalizeDateString(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final DateTime? parsed = DateTime.tryParse(raw);
    if (parsed == null) {
      return null;
    }
    return _dateOnly(parsed);
  }

  int _nextStreakDays({
    required int currentStreak,
    required String? previousDate,
    required DateTime now,
  }) {
    if (previousDate == null) {
      return 1;
    }

    final DateTime previousDay =
        DateTime.tryParse(previousDate) ?? DateTime(now.year, now.month, now.day);
    final DateTime todayDate = DateTime(now.year, now.month, now.day);
    final int dayGap = todayDate.difference(previousDay).inDays;

    if (dayGap <= 0) {
      return currentStreak == 0 ? 1 : currentStreak;
    }
    if (dayGap == 1) {
      return currentStreak + 1;
    }
    return 1;
  }
}
