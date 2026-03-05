import 'package:flutter/material.dart';

import '../../../../core/theme/aero_colors.dart';
import '../../../../core/ui/widgets/aero_background.dart';
import '../../../../core/ui/widgets/glass_card.dart';
import '../../../../core/ui/widgets/glossy_button.dart';
import '../../domain/models/quiz_question_instance.dart';

class ExplanationPage extends StatelessWidget {
  const ExplanationPage({
    super.key,
    required this.question,
    required this.selectedIndex,
    required this.gainedScore,
  });

  final QuizQuestionInstance question;
  final int selectedIndex;
  final int gainedScore;

  @override
  Widget build(BuildContext context) {
    final bool isCorrect = question.isCorrect(selectedIndex);

    return Scaffold(
      appBar: AppBar(
        title: const Text('判定と解説'),
      ),
      body: AeroBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: <Widget>[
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
                    isCorrect ? '判断は妥当です。' : '前提や因果のつながりを見直します。',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '獲得スコア  +$gainedScore',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _Block(
                    title: '要点',
                    body: question.explanation.summary,
                  ),
                  const SizedBox(height: 12),
                  _Block(
                    title: '理由',
                    body: question.explanation.reason,
                  ),
                  const SizedBox(height: 12),
                  _Block(
                    title: '判断のポイント',
                    body: question.explanation.point,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '正解: ${question.correctChoiceLabel}. ${question.correctChoice}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlossyButton(
              label: '次の問題へ',
              icon: Icons.navigate_next_rounded,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          body,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
