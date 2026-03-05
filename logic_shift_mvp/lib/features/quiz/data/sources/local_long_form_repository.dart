import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/models/long_form_question.dart';

class LocalLongFormRepository {
  static const List<String> _assetCandidates = <String>[
    'assets/data/long_form_cases.json',
    'logic_shift_mvp/assets/data/long_form_cases.json',
  ];

  Future<List<LongFormQuestion>> loadQuestions() async {
    final String raw = await _loadSeedData();
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (dynamic item) =>
              LongFormQuestion.fromJson(item as Map<String, dynamic>),
        )
        .toList(growable: false);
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
        FlutterError('Unable to load long form case asset from bundle.');
  }
}
