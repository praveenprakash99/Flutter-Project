import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/question.dart';
import '../models/quiz_category.dart';

/// Exception thrown when live quiz questions cannot be fetched.
class QuizApiException implements Exception {
  const QuizApiException(this.message, {this.isNetworkError = false});

  final String message;
  final bool isNetworkError;

  @override
  String toString() => message;
}

/// Fetches multiple-choice questions from the public Open Trivia Database API.
class QuizApiService {
  QuizApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const String _baseUrl = 'https://opentdb.com/api.php';
  static const Duration _timeout = Duration(seconds: 12);

  /// Fetches [amount] multiple-choice questions for [category] and [difficulty].
  /// If OpenTDB has fewer questions for a strict difficulty filter (response_code 1),
  /// retries once without the difficulty filter so the category stays playable.
  Future<List<QuizQuestion>> fetchQuestions({
    required QuizCategory category,
    required QuizDifficulty difficulty,
    required int amount,
  }) async {
    if (amount <= 0) {
      return const [];
    }

    final strictResults = await _requestBatch(
      category: category,
      difficulty: difficulty,
      amount: amount,
    );

    if (strictResults.isNotEmpty) {
      return strictResults;
    }

    // Fallback query without difficulty filter if OpenTDB returned response_code 1.
    return _requestBatch(
      category: category,
      difficulty: null,
      amount: amount,
    );
  }

  Future<List<QuizQuestion>> _requestBatch({
    required QuizCategory category,
    required QuizDifficulty? difficulty,
    required int amount,
  }) async {
    final queryParams = <String, String>{
      'amount': amount.clamp(1, 50).toString(),
      'category': category.openTdbCategoryId.toString(),
      'type': 'multiple',
    };

    if (difficulty != null) {
      queryParams['difficulty'] = difficulty.apiValue;
    }

    final uri = Uri.parse(_baseUrl).replace(queryParameters: queryParams);

    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode == 429) {
        throw const QuizApiException(
          'Quiz server rate limit reached. Please wait a few seconds and retry.',
        );
      }

      if (response.statusCode != 200) {
        throw QuizApiException(
          'Unable to reach quiz server (HTTP ${response.statusCode}).',
        );
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final responseCode = payload['response_code'] as int? ?? -1;

      if (responseCode == 1) {
        // No results for this exact query.
        return const [];
      }

      if (responseCode == 5) {
        throw const QuizApiException(
          'Too many requests to the quiz API. Please wait 5 seconds and tap Retry.',
        );
      }

      if (responseCode != 0) {
        throw QuizApiException(
          'Quiz API returned an unexpected status (code $responseCode).',
        );
      }

      final rawResults = payload['results'] as List<dynamic>? ?? const [];
      return rawResults
          .whereType<Map<String, dynamic>>()
          .map(
            (item) => QuizQuestion.fromOpenTdbJson(
              item,
              categoryId: category.id,
            ),
          )
          .toList();
    } on SocketException {
      throw const QuizApiException(
        'No internet connection. Connect to a network to fetch live questions, or add custom questions locally.',
        isNetworkError: true,
      );
    } on TimeoutException {
      throw const QuizApiException(
        'Connection timed out while loading questions. Please try again.',
        isNetworkError: true,
      );
    } on FormatException {
      throw const QuizApiException(
        'Received invalid data from the quiz server.',
      );
    } on http.ClientException catch (e) {
      throw QuizApiException(
        'Network request failed: ${e.message}',
        isNetworkError: true,
      );
    }
  }
}
