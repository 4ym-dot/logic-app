enum QuizMode {
  random5,
  category,
  mixed,
  endless;

  String get label {
    switch (this) {
      case QuizMode.random5:
        return 'Random 5';
      case QuizMode.category:
        return 'カテゴリ';
      case QuizMode.mixed:
        return 'ミックス';
      case QuizMode.endless:
        return 'Endless';
    }
  }

  String get description {
    switch (this) {
      case QuizMode.random5:
        return 'カテゴリ横断で、テンポよく5問を出題します。';
      case QuizMode.category:
        return '選んだカテゴリを集中して5問を出題します。';
      case QuizMode.mixed:
        return '4カテゴリを散らして5問を出題します。';
      case QuizMode.endless:
        return '5問ごとに区切りながら、続けたいだけ進められます。';
    }
  }

  bool get usesDifficulty {
    switch (this) {
      case QuizMode.random5:
        return false;
      case QuizMode.category:
      case QuizMode.mixed:
      case QuizMode.endless:
        return true;
    }
  }
}
