import 'package:flutter/material.dart';

import '../../../../core/ui/widgets/aero_background.dart';
import '../../../../core/ui/widgets/glass_card.dart';
import '../../../../core/ui/widgets/glossy_button.dart';

enum MiniResultAction {
  continuePlaying,
  backHome,
}

class MiniResultPage extends StatelessWidget {
  const MiniResultPage({
    super.key,
    required this.correctCount,
    required this.score,
    required this.grade,
    this.allowContinue = false,
    this.questionCount = 5,
  });

  final int correctCount;
  final int score;
  final String grade;
  final bool allowContinue;
  final int questionCount;

  String get _appBarTitle =>
      allowContinue ? 'Endless チェックポイント' : '5問完了';

  String get _headline =>
      allowContinue ? 'ENDLESS CHECKPOINT' : '5問完了';

  String get _supportingText => allowContinue
      ? 'ここまでの5問を集計しました。次の5問へ進むか、いったんホームへ戻るかを選べます。'
      : '今回の5問セットの結果です。';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_appBarTitle),
        automaticallyImplyLeading: false,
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
                    _headline,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _supportingText,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '正解数  $correctCount / $questionCount',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '獲得スコア  $score',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '評価  $grade',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (allowContinue) ...<Widget>[
              GlossyButton(
                label: '次の5問へ進む',
                icon: Icons.skip_next_rounded,
                onPressed: () => Navigator.of(context)
                    .pop(MiniResultAction.continuePlaying),
              ),
              const SizedBox(height: 12),
            ],
            GlossyButton(
              label: allowContinue ? 'いったんホームへ戻る' : 'ホームへ戻る',
              icon: Icons.home_rounded,
              onPressed: () =>
                  Navigator.of(context).pop(MiniResultAction.backHome),
            ),
          ],
        ),
      ),
    );
  }
}
