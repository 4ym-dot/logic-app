import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/models/question.dart';

class LocalQuestionRepository {
  static const List<String> _assetCandidates = <String>[
    'assets/data/questions_seed.json',
    'logic_shift_mvp/assets/data/questions_seed.json',
  ];

  Future<List<Question>> loadQuestions() async {
    final String raw = await _loadSeedData();
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((dynamic item) => Question.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<String> _loadSeedData() async {
    FlutterError? lastError;

    for (final String assetPath in _assetCandidates) {
      try {
        return await rootBundle.loadString(assetPath);
      } on FlutterError catch (error) {
        lastError = error;
      }
    }

    throw lastError ??
        FlutterError('Unable to load question seed asset from bundle.');
  }
}
