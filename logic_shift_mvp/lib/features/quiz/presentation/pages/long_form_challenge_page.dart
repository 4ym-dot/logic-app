import 'package:flutter/material.dart';

import '../../../../core/theme/aero_colors.dart';
import '../../../../core/ui/widgets/aero_background.dart';
import '../../../../core/ui/widgets/choice_tile.dart';
import '../../../../core/ui/widgets/glass_card.dart';
import '../../../../core/ui/widgets/glossy_button.dart';
import '../../../../core/ui/widgets/stat_chip.dart';
import '../../domain/models/long_form_question.dart';
import '../../domain/models/long_form_question_instance.dart';
import '../../domain/models/long_form_result.dart';
import '../../domain/services/long_form_session_builder.dart';

class LongFormChallengePage extends StatefulWidget {
  const LongFormChallengePage({
    super.key,
    required this.questions,
  });

  final List<LongFormQuestion> questions;

  @override
  State<LongFormChallengePage> createState() => _LongFormChallengePageState();
}

class _LongFormChallengePageState extends State<LongFormChallengePage> {
  final LongFormSessionBuilder _sessionBuilder = LongFormSessionBuilder();

  late final List<LongFormQuestionInstance> _sessionQuestions;
  int _index = 0;
  int? _selectedIndex;
  bool _revealed = false;
  int _correctCount = 0;

  LongFormQuestionInstance get _current => _sessionQuestions[_index];

  @override
  void initState() {
    super.initState();
    _sessionQuestions = _sessionBuilder.buildSession(
      allQuestions: widget.questions,
    );
  }

  void _submit() {
    if (_selectedIndex == null || _revealed) {
      return;
    }

    final bool isCorrect = _selectedIndex == _current.correctIndex;
    setState(() {
      _revealed = true;
      if (isCorrect) {
        _correctCount += 1;
      }
    });
  }

  void _next() {
    if (_index == _sessionQuestions.length - 1) {
      Navigator.of(context).pop(
        LongFormResult(
          totalAnswered: _sessionQuestions.length,
          totalCorrect: _correctCount,
        ),
      );
      return;
    }

    setState(() {
      _index += 1;
      _selectedIndex = null;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isCorrect =
        _selectedIndex != null && _selectedIndex == _current.correctIndex;

    return Scaffold(
      appBar: AppBar(
        title: const Text('長文ケースチャレンジ'),
      ),
      body: AeroBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: <Widget>[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                StatChip(
                  label: 'CASE',
                  value: '${_index + 1}/${_sessionQuestions.length}',
                  icon: Icons.article_outlined,
                ),
                StatChip(
                  label: 'カテゴリ',
                  value: _current.categoryLabel,
                  icon: Icons.category_rounded,
                ),
                StatChip(
                  label: '正解数',
                  value: '$_correctCount',
                  icon: Icons.verified_rounded,
                ),
              ],
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _current.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _current.prompt,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...List<Widget>.generate(_current.choices.length, (int choiceIndex) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ChoiceTile(
                  label: _current.choices[choiceIndex],
                  index: choiceIndex,
                  isSelected: _selectedIndex == choiceIndex,
                  onTap: _revealed
                      ? () {}
                      : () => setState(() => _selectedIndex = choiceIndex),
                ),
              );
            }),
            const SizedBox(height: 8),
            GlossyButton(
              label: _revealed
                  ? (_index == _sessionQuestions.length - 1
                      ? '結果を保存して戻る'
                      : '次へ進む')
                  : '判定を見る',
              icon: _revealed
                  ? Icons.arrow_forward_rounded
                  : Icons.fact_check_rounded,
              onPressed: _revealed
                  ? _next
                  : _selectedIndex == null
                      ? null
                      : _submit,
            ),
            if (_revealed) ...<Widget>[
              const SizedBox(height: 16),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      isCorrect ? '正解' : '不正解',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: isCorrect
                                ? AeroColors.success
                                : AeroColors.primaryDark,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _current.explanationTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _current.explanation,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '正解: ${String.fromCharCode(65 + _current.correctIndex)}. ${_current.choices[_current.correctIndex]}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
