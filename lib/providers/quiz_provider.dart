import 'package:flutter/material.dart';
import '../data/models/quiz_model.dart';
import '../data/services/quiz_service.dart';

class QuizProvider extends ChangeNotifier {
  // ── State daftar quiz ────────────────────────────────────────────────
  List<QuizModel> quizzes     = [];
  int             page        = 1;
  bool            isLoading   = false;
  bool            isGenerating = false;
  bool            hasMore     = true;
  String?         errorMessage;

  // ── Fetch quiz list (infinite scroll) ───────────────────────────────
  Future<void> fetchQuizzes({VoidCallback? onUnauthorized}) async {
    if (isLoading || !hasMore) return;

    isLoading    = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await QuizService.getQuizzes(page: page, perPage: 10);

      final List data = result['data'] as List;

      if (data.isEmpty) {
        hasMore = false;
      } else {
        quizzes.addAll(
          data.map((e) => QuizModel.fromJson(e as Map<String, dynamic>)),
        );
        page++;

        // Jika sudah semua halaman selesai
        final total      = result['total']       as int;
        final totalPages = result['total_pages'] as int;
        if (page > totalPages || quizzes.length >= total) {
          hasMore = false;
        }
      }
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg == 'UNAUTHORIZED') {
        onUnauthorized?.call();
      } else {
        errorMessage = msg;
      }
    }

    isLoading = false;
    notifyListeners();
  }

  // ── Reset dan fetch ulang dari halaman 1 ─────────────────────────────
  Future<void> refreshQuizzes({VoidCallback? onUnauthorized}) async {
    quizzes  = [];
    page     = 1;
    hasMore  = true;
    await fetchQuizzes(onUnauthorized: onUnauthorized);
  }

  // ── Generate quiz baru ───────────────────────────────────────────────
  Future<bool> generateQuiz({
    required String        topic,
    required String        difficulty,
    required int           total,
    VoidCallback?          onUnauthorized,
  }) async {
    isGenerating = true;
    errorMessage = null;
    notifyListeners();

    try {
      await QuizService.generateQuiz(
        topic:      topic,
        difficulty: difficulty,
        total:      total,
      );

      // Refresh list dari awal setelah generate sukses
      await refreshQuizzes(onUnauthorized: onUnauthorized);
      isGenerating = false;
      notifyListeners();
      return true;

    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      if (msg == 'UNAUTHORIZED') {
        onUnauthorized?.call();
      } else {
        errorMessage = msg;
      }
      isGenerating = false;
      notifyListeners();
      return false;
    }
  }
}
