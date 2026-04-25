import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/quiz_model.dart';
import '../../data/models/question_model.dart';
import '../../data/services/quiz_service.dart';
import 'quiz_submit_screen.dart';

class QuizDetailScreen extends StatefulWidget {
  final int quizId;
  const QuizDetailScreen({super.key, required this.quizId});

  @override
  State<QuizDetailScreen> createState() => _QuizDetailScreenState();
}

class _QuizDetailScreenState extends State<QuizDetailScreen> {
  QuizModel? _quiz;
  bool       _isLoading = true;
  String?    _error;

  static const _difficultyColor = {
    'easy':   Color(0xFF10B981),
    'medium': Color(0xFFF59E0B),
    'hard':   Color(0xFFEF4444),
  };

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final quiz = await QuizService.getQuizDetail(widget.quizId);
      setState(() { _quiz = quiz; _isLoading = false; });
    } catch (e) {
      setState(() {
        _error     = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // ── Warna opsi: highlight correct answer ─────────────────────────────
  Color _optionColor(String optionLetter, String correctAnswer) {
    return optionLetter == correctAnswer
        ? const Color(0xFF10B981)
        : Colors.transparent;
  }

  // ── Warna border opsi ────────────────────────────────────────────────
  Color _optionBorderColor(String optionLetter, String correctAnswer) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return optionLetter == correctAnswer
        ? const Color(0xFF10B981)
        : isDark
            ? Colors.white12
            : Colors.grey.shade200;
  }

  Widget _buildOptionTile({
    required String       letter,
    required String       text,
    required String       correctAnswer,
  }) {
    final isCorrect = letter == correctAnswer;
    return Container(
      margin:  const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        _optionColor(letter, correctAnswer)
            .withValues(alpha: isCorrect ? 0.12 : 0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _optionBorderColor(letter, correctAnswer),
          width: isCorrect ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: isCorrect
                  ? const Color(0xFF10B981)
                  : AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                letter,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isCorrect ? Colors.white : AppTheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize:   14,
                height:     1.4,
                fontWeight: isCorrect ? FontWeight.w600 : FontWeight.normal,
                color:      isCorrect ? const Color(0xFF10B981) : null,
              ),
            ),
          ),
          if (isCorrect)
            const Icon(
              Icons.check_circle,
              color: Color(0xFF10B981),
              size:  20,
            ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(QuestionModel q, int number) {
    return Container(
      margin:  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color:        Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset:     const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Nomor soal ────────────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color:        AppTheme.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Soal $number',
                  style: const TextStyle(
                    color:      Colors.white,
                    fontSize:   12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color:        const Color(0xFF10B981).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 12),
                    const SizedBox(width: 4),
                    Text(
                      'Jawaban: ${q.correctAnswer}',
                      style: const TextStyle(
                        color:      Color(0xFF10B981),
                        fontSize:   11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── Pertanyaan ────────────────────────────────────────────────
          Text(
            q.questionText,
            style: const TextStyle(
              fontSize:   15,
              fontWeight: FontWeight.w600,
              height:     1.5,
            ),
          ),

          const SizedBox(height: 16),

          // ── Opsi A–D ─────────────────────────────────────────────────
          _buildOptionTile(
            letter:        'A',
            text:          q.optionA,
            correctAnswer: q.correctAnswer,
          ),
          _buildOptionTile(
            letter:        'B',
            text:          q.optionB,
            correctAnswer: q.correctAnswer,
          ),
          _buildOptionTile(
            letter:        'C',
            text:          q.optionC,
            correctAnswer: q.correctAnswer,
          ),
          _buildOptionTile(
            letter:        'D',
            text:          q.optionD,
            correctAnswer: q.correctAnswer,
          ),

          // ── Explanation ───────────────────────────────────────────────
          if (q.explanation.isNotEmpty) ...[
            const Divider(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:        Colors.amber.shade50.withValues(alpha:
                    Theme.of(context).brightness == Brightness.dark ? 0.05 : 1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline,
                      color: Colors.amber.shade600, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      q.explanation,
                      style: TextStyle(
                        fontSize: 13,
                        height:   1.5,
                        color:    Theme.of(context).brightness == Brightness.dark
                            ? Colors.amber.shade200
                            : Colors.amber.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _quiz?.topic ?? 'Detail Quiz',
          style: const TextStyle(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (_quiz != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (_difficultyColor[_quiz!.difficulty] ??
                          AppTheme.primary)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _quiz!.difficulty.toUpperCase(),
                  style: TextStyle(
                    color: _difficultyColor[_quiz!.difficulty] ?? AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize:   12,
                  ),
                ),
              ),
            ),
        ],
      ),

      // ── Tombol Kerjakan Quiz ─────────────────────────────────────────
      bottomNavigationBar: _quiz != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizSubmitScreen(quiz: _quiz!),
                    ),
                  ),
                  icon:  const Icon(Icons.play_arrow_rounded),
                  label: const Text(
                    'Kerjakan Quiz',
                    style: TextStyle(
                      fontSize:   16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
            )
          : null,

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline,
                            size: 56, color: Colors.red.shade400),
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadDetail,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: _quiz!.questions.length,
                  itemBuilder: (_, i) =>
                      _buildQuestionCard(_quiz!.questions[i], i + 1),
                ),
    );
  }
}
