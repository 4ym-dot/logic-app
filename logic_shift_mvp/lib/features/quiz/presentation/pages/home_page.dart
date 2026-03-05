import 'package:flutter/material.dart';

import '../../../../core/ui/widgets/aero_background.dart';
import '../../../../core/ui/widgets/glass_card.dart';
import '../../../../core/ui/widgets/glossy_button.dart';
import '../../../../core/ui/widgets/stat_chip.dart';
import '../../data/sources/local_long_form_repository.dart';
import '../../data/sources/local_question_repository.dart';
import '../../data/sources/progress_local_store.dart';
import '../../domain/enums/category.dart';
import '../../domain/enums/difficulty.dart';
import '../../domain/enums/quiz_mode.dart';
import '../../domain/models/long_form_question.dart';
import '../../domain/models/long_form_result.dart';
import '../../domain/models/question.dart';
import '../../domain/models/quiz_result.dart';
import 'long_form_challenge_page.dart';
import 'progress_page.dart';
import 'quiz_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final LocalQuestionRepository _repository = LocalQuestionRepository();
  final LocalLongFormRepository _longFormRepository = LocalLongFormRepository();
  final ProgressLocalStore _progressStore = ProgressLocalStore();

  QuizMode _mode = QuizMode.mixed;
  QuizDifficulty _difficulty = QuizDifficulty.easy;
  QuizCategory _category = QuizCategory.mixed;
  List<Question> _allQuestions = const <Question>[];
  List<LongFormQuestion> _longFormQuestions = const <LongFormQuestion>[];
  bool _isLoading = true;

  int _totalScore = 0;
  int _totalAnswered = 0;
  int _totalCorrect = 0;
  double _accuracy = 0;
  int _maxCombo = 0;
  int _sessionCount = 0;
  int _streakDays = 0;
  String? _lastPlayedDate;
  int _longFormSessionCount = 0;
  int _longFormAnswered = 0;
  int _longFormCorrect = 0;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final List<Question> questions = await _repository.loadQuestions();
    final List<LongFormQuestion> longFormQuestions =
        await _longFormRepository.loadQuestions();
    final ProgressData progress = await _progressStore.load();
    if (!mounted) {
      return;
    }
    setState(() {
      _allQuestions = questions;
      _longFormQuestions = longFormQuestions;
      _totalScore = progress.totalScore;
      _totalAnswered = progress.totalAnswered;
      _totalCorrect = progress.totalCorrect;
      _accuracy = progress.accuracy;
      _maxCombo = progress.maxCombo;
      _sessionCount = progress.sessionCount;
      _streakDays = progress.streakDays;
      _lastPlayedDate = progress.lastPlayedDate;
      _longFormSessionCount = progress.longFormSessionCount;
      _longFormAnswered = progress.longFormAnswered;
      _longFormCorrect = progress.longFormCorrect;
      _isLoading = false;
    });
  }

  Future<void> _startQuiz() async {
    if (_isLoading || _allQuestions.isEmpty) {
      return;
    }

    final QuizResult? result = await Navigator.of(context).push<QuizResult>(
      MaterialPageRoute<QuizResult>(
        builder: (_) => QuizPage(
          allQuestions: _allQuestions,
          difficulty: _difficulty,
          category: _category,
          mode: _mode,
        ),
      ),
    );

    if (result == null || !mounted) {
      return;
    }

    final ProgressData updated = await _progressStore.applyQuizResult(result);

    if (!mounted) {
      return;
    }

    setState(() {
      _totalScore = updated.totalScore;
      _totalAnswered = updated.totalAnswered;
      _totalCorrect = updated.totalCorrect;
      _accuracy = updated.accuracy;
      _maxCombo = updated.maxCombo;
      _sessionCount = updated.sessionCount;
      _streakDays = updated.streakDays;
      _lastPlayedDate = updated.lastPlayedDate;
      _longFormSessionCount = updated.longFormSessionCount;
      _longFormAnswered = updated.longFormAnswered;
      _longFormCorrect = updated.longFormCorrect;
    });
  }

  void _openProgress() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProgressPage(
          totalScore: _totalScore,
          totalAnswered: _totalAnswered,
          totalCorrect: _totalCorrect,
          accuracy: _accuracy,
          maxCombo: _maxCombo,
          sessionCount: _sessionCount,
          streakDays: _streakDays,
          lastPlayedDate: _lastPlayedDate,
          longFormSessionCount: _longFormSessionCount,
          longFormAnswered: _longFormAnswered,
          longFormCorrect: _longFormCorrect,
        ),
      ),
    );
  }

  Future<void> _openLongFormChallenge() async {
    if (_isLoading || _longFormQuestions.isEmpty) {
      return;
    }

    final LongFormResult? result =
        await Navigator.of(context).push<LongFormResult>(
      MaterialPageRoute<LongFormResult>(
        builder: (_) => LongFormChallengePage(
          questions: _longFormQuestions,
        ),
      ),
    );

    if (result == null || !mounted) {
      return;
    }

    final ProgressData updated = await _progressStore.applyLongFormResult(result);
    if (!mounted) {
      return;
    }

    setState(() {
      _streakDays = updated.streakDays;
      _lastPlayedDate = updated.lastPlayedDate;
      _longFormSessionCount = updated.longFormSessionCount;
      _longFormAnswered = updated.longFormAnswered;
      _longFormCorrect = updated.longFormCorrect;
    });
  }

  void _updateMode(QuizMode mode) {
    setState(() {
      _mode = mode;
      if (mode == QuizMode.category && _category == QuizCategory.mixed) {
        _category = QuizCategory.assumption;
      }
      if (mode == QuizMode.mixed) {
        _category = QuizCategory.mixed;
      }
    });
  }

  List<QuizCategory> get _availableCategories {
    switch (_mode) {
      case QuizMode.category:
        return QuizCategory.selectableValues;
      case QuizMode.endless:
        return QuizCategory.values;
      case QuizMode.random5:
      case QuizMode.mixed:
        return const <QuizCategory>[];
    }
  }

  String get _modeDescription => _mode.description;

  String get _startButtonLabel {
    switch (_mode) {
      case QuizMode.random5:
        return 'Random 5 を開始';
      case QuizMode.category:
      case QuizMode.mixed:
        return '5問チャレンジを開始';
      case QuizMode.endless:
        return 'Endless を開始';
    }
  }

  double get _longFormAccuracy =>
      _longFormAnswered == 0 ? 0 : (_longFormCorrect / _longFormAnswered) * 100;

  @override
  Widget build(BuildContext context) {
    final double accuracy = _accuracy * 100;

    return Scaffold(
      body: AeroBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'LOGIC SHIFT',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                IconButton(
                  onPressed: _openProgress,
                  icon: const Icon(Icons.insights_rounded),
                  tooltip: '進捗',
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '思考のズレを、5問で補正。',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '出題モード',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: QuizMode.values.map((QuizMode value) {
                      return ChoiceChip(
                        selected: _mode == value,
                        onSelected: (_) => _updateMode(value),
                        label: Text(value.label),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _modeDescription,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (_mode.usesDifficulty) ...<Widget>[
                    const SizedBox(height: 18),
                    Text(
                      '難易度',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: QuizDifficulty.values.map((QuizDifficulty value) {
                        return ChoiceChip(
                          selected: _difficulty == value,
                          onSelected: (_) => setState(() => _difficulty = value),
                          label: Text(value.label),
                        );
                      }).toList(),
                    ),
                  ],
                  if (_availableCategories.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 18),
                    Text(
                      'カテゴリ',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableCategories.map((QuizCategory value) {
                        return ChoiceChip(
                          selected: _category == value,
                          onSelected: (_) => setState(() => _category = value),
                          label: Text(value.label),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 20),
                  GlossyButton(
                    label: _isLoading ? '問題を読み込み中...' : _startButtonLabel,
                    icon: Icons.play_arrow_rounded,
                    onPressed: _isLoading ? null : _startQuiz,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                StatChip(
                  label: '総スコア',
                  value: '$_totalScore',
                  icon: Icons.auto_awesome,
                ),
                StatChip(
                  label: '回答数',
                  value: '$_totalAnswered',
                  icon: Icons.quiz_rounded,
                ),
                StatChip(
                  label: '正答率',
                  value: '${accuracy.toStringAsFixed(0)}%',
                  icon: Icons.track_changes_rounded,
                ),
                StatChip(
                  label: '連続日数',
                  value: '$_streakDays',
                  icon: Icons.local_fire_department_rounded,
                ),
                StatChip(
                  label: 'セッション',
                  value: '$_sessionCount',
                  icon: Icons.timelapse_rounded,
                ),
              ],
            ),
            const SizedBox(height: 18),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '長文ケースチャレンジ',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '毎回ランダムな5件を読み込み、状況整理と判断の筋道を4択で見抜く練習です。',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: <Widget>[
                      StatChip(
                        label: 'ケース数',
                        value: '${_longFormQuestions.length}件',
                        icon: Icons.article_rounded,
                      ),
                      StatChip(
                        label: '挑戦回数',
                        value: '$_longFormSessionCount',
                        icon: Icons.psychology_alt_rounded,
                      ),
                      StatChip(
                        label: '正答率',
                        value: '${_longFormAccuracy.toStringAsFixed(0)}%',
                        icon: Icons.work_outline_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  GlossyButton(
                    label: '長文問題に挑戦',
                    icon: Icons.menu_book_rounded,
                    onPressed:
                        _isLoading || _longFormQuestions.isEmpty ? null : _openLongFormChallenge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
