import 'package:flutter/material.dart';

import '../../../../core/ui/widgets/aero_background.dart';
import '../../../../core/ui/widgets/glass_card.dart';
import '../../../../core/ui/widgets/stat_chip.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({
    super.key,
    required this.totalScore,
    required this.totalAnswered,
    required this.totalCorrect,
    required this.accuracy,
    required this.maxCombo,
    required this.sessionCount,
    required this.streakDays,
    required this.lastPlayedDate,
    required this.longFormSessionCount,
    required this.longFormAnswered,
    required this.longFormCorrect,
  });

  final int totalScore;
  final int totalAnswered;
  final int totalCorrect;
  final double accuracy;
  final int maxCombo;
  final int sessionCount;
  final int streakDays;
  final String? lastPlayedDate;
  final int longFormSessionCount;
  final int longFormAnswered;
  final int longFormCorrect;

  @override
  Widget build(BuildContext context) {
    final double accuracyPercent = accuracy * 100;
    final double longFormAccuracyPercent =
        longFormAnswered == 0 ? 0 : (longFormCorrect / longFormAnswered) * 100;

    String lastPlayedLabel = '未プレイ';
    if (lastPlayedDate != null) {
      final DateTime? parsed = DateTime.tryParse(lastPlayedDate!);
      if (parsed != null) {
        lastPlayedLabel =
            '${parsed.year}/${parsed.month.toString().padLeft(2, '0')}/${parsed.day.toString().padLeft(2, '0')}';
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('進捗'),
      ),
      body: AeroBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: <Widget>[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                StatChip(label: '総スコア', value: '$totalScore'),
                StatChip(label: '総回答数', value: '$totalAnswered'),
                StatChip(label: '総正解数', value: '$totalCorrect'),
                StatChip(label: '正答率', value: '${accuracyPercent.toStringAsFixed(0)}%'),
                StatChip(label: '長文回数', value: '$longFormSessionCount'),
                StatChip(
                  label: '長文正答率',
                  value: '${longFormAccuracyPercent.toStringAsFixed(0)}%',
                ),
              ],
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'セッション数: $sessionCount',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '最大コンボ: $maxCombo',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '連続日数: $streakDays',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '最終プレイ: $lastPlayedLabel',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '進捗は端末内に保存されます。',
                    style: Theme.of(context).textTheme.bodyLarge,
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
