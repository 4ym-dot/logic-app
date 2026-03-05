class QuizResult {
  const QuizResult({
    required this.totalAnswered,
    required this.totalCorrect,
    required this.totalScore,
    required this.maxCombo,
  });

  final int totalAnswered;
  final int totalCorrect;
  final int totalScore;
  final int maxCombo;

  double get accuracy =>
      totalAnswered == 0 ? 0 : totalCorrect / totalAnswered;
}
