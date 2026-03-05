class LongFormResult {
  const LongFormResult({
    required this.totalAnswered,
    required this.totalCorrect,
  });

  final int totalAnswered;
  final int totalCorrect;

  double get accuracy => totalAnswered == 0 ? 0 : totalCorrect / totalAnswered;
}
