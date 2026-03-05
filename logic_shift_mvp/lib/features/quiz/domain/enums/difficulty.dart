enum QuizDifficulty {
  easy,
  medium,
  hard;

  String get label {
    switch (this) {
      case QuizDifficulty.easy:
        return '初級';
      case QuizDifficulty.medium:
        return '中級';
      case QuizDifficulty.hard:
        return '上級';
    }
  }

  static QuizDifficulty fromString(String value) {
    switch (value) {
      case 'medium':
        return QuizDifficulty.medium;
      case 'hard':
        return QuizDifficulty.hard;
      default:
        return QuizDifficulty.easy;
    }
  }
}
