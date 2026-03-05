import 'package:flutter/material.dart';

import '../../../../core/theme/aero_colors.dart';
import '../../../../core/ui/widgets/aero_background.dart';
import '../../../../core/ui/widgets/choice_tile.dart';
import '../../../../core/ui/widgets/glass_card.dart';
import '../../../../core/ui/widgets/glossy_button.dart';
import '../../../../core/ui/widgets/stat_chip.dart';
import '../../domain/enums/category.dart';
import '../../domain/enums/difficulty.dart';
import '../../domain/enums/quiz_mode.dart';
import '../../domain/models/question.dart';
import '../../domain/models/quiz_question_instance.dart';
import '../../domain/models/quiz_result.dart';
import '../../domain/services/quiz_engine.dart';
import 'explanation_page.dart';
import 'mini_result_page.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({
    super.key,
    required this.allQuestions,
    required this.difficulty,
    required this.category,
    required this.mode,
  });

  final List<Question> allQuestions;
  final QuizDifficulty difficulty;
  final QuizCategory category;
  final QuizMode mode;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final QuizEngine _engine = QuizEngine();
  final Set<String> _askedQuestionIds = <String>{};

  late List<QuizQuestionInstance> _currentSet;
  int _setIndex = 0;
  int? _selectedIndex;

  int _setCorrect = 0;
  int _setScore = 0;
  int _currentCombo = 0;

  int _totalAnswered = 0;
  int _totalCorrect = 0;
  int _totalScore = 0;
  int _maxCombo = 0;

  @override
  void initState() {
    super.initState();
    _buildFreshSet();
  }

  void _buildFreshSet() {
    _currentSet = _engine.buildSet(
      allQuestions: widget.allQuestions,
      difficulty: widget.difficulty,
      category: widget.category,
      mode: widget.mode,
      excludeQuestionIds:
          widget.mode == QuizMode.endless ? _askedQuestionIds : const <String>{},
    );
    _askedQuestionIds.addAll(_currentSet.map((QuizQuestionInstance item) => item.id));
    _setIndex = 0;
    _selectedIndex = null;
    _setCorrect = 0;
    _setScore = 0;
    _currentCombo = 0;
    if (_currentSet.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    }
  }

  Future<void> _submitAnswer() async {
    if (_selectedIndex == null) {
      return;
    }

    final QuizQuestionInstance current = _currentSet[_setIndex];
    final bool isCorrect = current.isCorrect(_selectedIndex!);
    _currentCombo = isCorrect ? _currentCombo + 1 : 0;
    if (_currentCombo > _maxCombo) {
      _maxCombo = _currentCombo;
    }

    final int gained =
        _engine.scoreForAnswer(isCorrect: isCorrect, combo: _currentCombo);
    if (isCorrect) {
      _setCorrect += 1;
      _totalCorrect += 1;
    }

    _setScore += gained;
    _totalScore += gained;
    _totalAnswered += 1;

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ExplanationPage(
          question: current,
          selectedIndex: _selectedIndex!,
          gainedScore: gained,
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    if (_setIndex == QuizEngine.questionsPerSet - 1) {
      final MiniResultAction? action =
          await Navigator.of(context).push<MiniResultAction>(
        MaterialPageRoute<MiniResultAction>(
          builder: (_) => MiniResultPage(
            correctCount: _setCorrect,
            score: _setScore,
            grade: _engine.gradeFor(correctCount: _setCorrect),
            allowContinue: widget.mode == QuizMode.endless,
            questionCount: _currentSet.length,
          ),
        ),
      );

      if (!mounted) {
        return;
      }

      if (widget.mode == QuizMode.endless &&
          action == MiniResultAction.continuePlaying) {
        setState(() {
          _buildFreshSet();
        });
        return;
      }

      Navigator.of(context).pop(
        QuizResult(
          totalAnswered: _totalAnswered,
          totalCorrect: _totalCorrect,
          totalScore: _totalScore,
          maxCombo: _maxCombo,
        ),
      );
      return;
    }

    setState(() {
      _setIndex += 1;
      _selectedIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentSet.isEmpty) {
      return const Scaffold(
        body: SizedBox.shrink(),
      );
    }

    final QuizQuestionInstance current = _currentSet[_setIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mode == QuizMode.endless ? 'Endless' : '5問チャレンジ'),
      ),
      body: AeroBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: <Widget>[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                StatChip(label: 'Q', value: '${_setIndex + 1}/5'),
                StatChip(label: 'MODE', value: widget.mode.label),
                if (widget.mode.usesDifficulty)
                  StatChip(label: '難易度', value: widget.difficulty.label),
                StatChip(label: 'スコア', value: '$_totalScore'),
                StatChip(label: 'コンボ', value: '$_currentCombo'),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: Container(
                height: 8,
                color: Colors.white.withValues(alpha: 0.32),
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  tween: Tween<double>(
                    end: (_setIndex + 1) / _currentSet.length,
                  ),
                  builder: (BuildContext context, double value, Widget? child) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: value,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: <Color>[
                                Color(0xFFBDF8FF),
                                AeroColors.primary,
                              ],
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: AeroColors.primary.withValues(alpha: 0.25),
                                blurRadius: 14,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.04, 0.02),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Column(
                key: ValueKey<String>(current.id),
                children: <Widget>[
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          current.category.label,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          current.prompt,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List<Widget>.generate(current.choices.length, (int index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ChoiceTile(
                        label: current.choices[index],
                        index: index,
                        isSelected: _selectedIndex == index,
                        onTap: () => setState(() => _selectedIndex = index),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: GlossyButton(
                key: ValueKey<bool>(_selectedIndex == null),
                label: '回答する',
                icon: Icons.arrow_forward_rounded,
                onPressed: _selectedIndex == null ? null : _submitAnswer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
