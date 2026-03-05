class LongFormQuestion {
  const LongFormQuestion({
    required this.id,
    required this.title,
    required this.categoryLabel,
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    required this.explanationTitle,
    required this.explanation,
  });

  final String id;
  final String title;
  final String categoryLabel;
  final String prompt;
  final List<String> choices;
  final int correctIndex;
  final String explanationTitle;
  final String explanation;

  factory LongFormQuestion.fromJson(Map<String, dynamic> json) {
    return LongFormQuestion(
      id: json['id'] as String,
      title: json['title'] as String,
      categoryLabel: json['categoryLabel'] as String,
      prompt: json['prompt'] as String,
      choices: List<String>.from(json['choices'] as List<dynamic>),
      correctIndex: json['correctIndex'] as int,
      explanationTitle: json['explanationTitle'] as String,
      explanation: json['explanation'] as String,
    );
  }
}
