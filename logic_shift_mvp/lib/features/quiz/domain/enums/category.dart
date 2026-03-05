enum QuizCategory {
  mixed,
  assumption,
  causality,
  condition,
  priority;

  static const List<QuizCategory> selectableValues = <QuizCategory>[
    QuizCategory.assumption,
    QuizCategory.causality,
    QuizCategory.condition,
    QuizCategory.priority,
  ];

  String get label {
    switch (this) {
      case QuizCategory.mixed:
        return 'ミックス';
      case QuizCategory.assumption:
        return '前提の見抜き';
      case QuizCategory.causality:
        return '因果関係';
      case QuizCategory.condition:
        return '条件整理';
      case QuizCategory.priority:
        return '優先順位判断';
    }
  }

  static QuizCategory fromString(String value) {
    switch (value) {
      case 'assumption':
        return QuizCategory.assumption;
      case 'causality':
        return QuizCategory.causality;
      case 'condition':
        return QuizCategory.condition;
      case 'priority':
        return QuizCategory.priority;
      default:
        return QuizCategory.mixed;
    }
  }
}
