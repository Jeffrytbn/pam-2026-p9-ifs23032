import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/quiz_model.dart';
import '../../data/models/question_model.dart';
import '../../data/services/quiz_service.dart';

class QuizSubmitScreen extends StatefulWidget {
  final QuizModel quiz;
  const QuizSubmitScreen({super.key, required this.quiz});

  @override
  State<QuizSubmitScreen> createState() => _QuizSubmitScreenState();
}

class _QuizSubmitScreenState extends State<QuizSubmitScreen> {
  // {question_id → pilihan jawaban user}
  final Map<int, String> _answers = {};

  bool                    _isSubmitting = false;
  Map<String, dynamic>?   _result;       // response dari backend
  String?                 _error;

  List<QuestionModel> get _questions => widget.quiz.questions;

  bool get _allAnswered => _questions.every((q) => _answers.containsKey(q.id));

  Future<void> _submit() async {
    if (!_allAnswered) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Harap jawab semua soal terlebih dahulu'),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() { _isSubmitting = true; _error = null; });

    try {
      final result = await QuizService.submitQuiz(
        quizId:  widget.quiz.id,
        answers: _answers,
      );
      setState(() { _result = result; _isSubmitting = false; });
    } catch (e) {
      setState(() {
        _error        = e.toString().replaceFirst('Exception: ', '');
        _isSubmitting = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_error!),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  // ────────────────────────────────────────────────────────────────────
  //  Widget: Soal + Radio
  // ────────────────────────────────────────────────────────────────────
  Widget _buildQuestionCard(QuestionModel q, int number) {
    final selected = _answers[q.id];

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
          // ── Nomor soal ──────────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color:        selected != null
                      ? AppTheme.primary
                      : Colors.grey.shade400,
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
              if (selected != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color:        AppTheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Dipilih: $selected',
                    style: const TextStyle(
                      color:      AppTheme.primary,
                      fontSize:   12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // ── Pertanyaan ───────────────────────────────────────────────
          Text(
            q.questionText,
            style: const TextStyle(
              fontSize:   15,
              fontWeight: FontWeight.w600,
              height:     1.5,
            ),
          ),

          const SizedBox(height: 14),

          // ── Radio opsi A–D ───────────────────────────────────────────
          ...['A', 'B', 'C', 'D'].map((letter) {
            final optText   = q.getOptionText(letter);
            final isSelected = selected == letter;

            return GestureDetector(
              onTap: () => setState(() => _answers[q.id] = letter),
              child: Container(
                margin:  const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primary.withValues(alpha: 0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primary
                        : Theme.of(context).brightness == Brightness.dark
                            ? Colors.white12
                            : Colors.grey.shade200,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width:  32, height: 32,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primary
                            : AppTheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          letter,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppTheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        optText,
                        style: TextStyle(
                          fontSize:   14,
                          height:     1.4,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: isSelected ? AppTheme.primary : null,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.radio_button_checked,
                        color: AppTheme.primary,
                        size:  20,
                      )
                    else
                      Icon(
                        Icons.radio_button_unchecked,
                        color: Colors.grey.shade400,
                        size:  20,
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────
  //  Widget: Hasil / Score Screen
  // ────────────────────────────────────────────────────────────────────
  Widget _buildResultScreen() {
    final score   = _result!['score']           as int;
    final correct = _result!['correct']         as int;
    final wrong   = _result!['wrong']           as int;
    final total   = _result!['total_questions'] as int;
    final results = _result!['results']         as List;

    final scoreColor = score >= 80
        ? const Color(0xFF10B981)
        : score >= 60
            ? const Color(0xFFF59E0B)
            : const Color(0xFFEF4444);

    final scoreEmoji = score >= 80
        ? '🎉'
        : score >= 60
            ? '👍'
            : '📚';

    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        // ── Score Banner ────────────────────────────────────────────────
        Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [scoreColor, scoreColor.withValues(alpha: 0.7)],
              begin:  Alignment.topLeft,
              end:    Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color:      scoreColor.withValues(alpha: 0.3),
                blurRadius: 16,
                offset:     const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                scoreEmoji,
                style: const TextStyle(fontSize: 48),
              ),
              const SizedBox(height: 12),
              Text(
                '$score',
                style: const TextStyle(
                  color:      Colors.white,
                  fontSize:   56,
                  fontWeight: FontWeight.bold,
                  height:     1,
                ),
              ),
              const Text(
                'SKOR',
                style: TextStyle(
                  color:          Colors.white70,
                  fontSize:       14,
                  letterSpacing:  3,
                  fontWeight:     FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _scoreChip('✅ Benar', '$correct/$total', Colors.white),
                  _scoreChip('❌ Salah', '$wrong/$total', Colors.white),
                ],
              ),
            ],
          ),
        ),

        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Pembahasan Soal',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
        ),

        // ── Detail per soal ─────────────────────────────────────────────
        ...results.asMap().entries.map((entry) {
          final i          = entry.key;
          final item       = entry.value as Map<String, dynamic>;
          final isCorrect  = item['is_correct'] as bool;
          final yourAnswer = item['your_answer']    as String;
          final corrAnswer = item['correct_answer'] as String;
          final explanation= item['explanation']    as String? ?? '';

          // Cari pertanyaan matching
          final q = _questions.firstWhere(
            (q) => q.id == (item['question_id'] as int),
            orElse: () => _questions[i < _questions.length ? i : 0],
          );

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:        isCorrect
                  ? const Color(0xFF10B981).withValues(alpha: 0.08)
                  : const Color(0xFFEF4444).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isCorrect
                    ? const Color(0xFF10B981).withValues(alpha: 0.3)
                    : const Color(0xFFEF4444).withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isCorrect ? Icons.check_circle : Icons.cancel,
                      color:  isCorrect
                          ? const Color(0xFF10B981)
                          : const Color(0xFFEF4444),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Soal ${i + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isCorrect
                            ? const Color(0xFF10B981)
                            : const Color(0xFFEF4444),
                      ),
                    ),
                    const Spacer(),
                    if (!isCorrect) ...[
                      Text(
                        'Kamu: $yourAnswer  ',
                        style: const TextStyle(
                          color:    Color(0xFFEF4444),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Benar: $corrAnswer',
                        style: const TextStyle(
                          color:    Color(0xFF10B981),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ] else
                      Text(
                        'Jawaban: $corrAnswer ✓',
                        style: const TextStyle(
                          color:    Color(0xFF10B981),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  q.questionText,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize:   14,
                    height:     1.4,
                  ),
                ),

                if (explanation.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lightbulb_outline,
                          color: Colors.amber, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          explanation,
                          style: TextStyle(
                            fontSize: 13,
                            height:   1.4,
                            color:    Theme.of(context).brightness ==
                                    Brightness.dark
                                ? Colors.amber.shade200
                                : Colors.amber.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _scoreChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color:      color,
            fontSize:   22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color:    color.withValues(alpha: 0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────────────
  //  Build
  // ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isResult = _result != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isResult ? 'Hasil Quiz' : 'Kerjakan Quiz',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        // Progress indicator saat mengerjakan (belum submit)
        bottom: isResult
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(
                  value: _questions.isEmpty
                      ? 0
                      : _answers.length / _questions.length,
                  backgroundColor: Colors.grey.shade200,
                  color:           AppTheme.primary,
                ),
              ),
      ),

      bottomNavigationBar: isResult
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon:  const Icon(Icons.arrow_back),
                  label: const Text(
                    'Kembali ke Detail',
                    style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Progress teks ──────────────────────────────────
                    Text(
                      'Terjawab: ${_answers.length} / ${_questions.length}',
                      style: TextStyle(
                        color:    Colors.grey.shade500,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // ── Tombol Submit ──────────────────────────────────
                    SizedBox(
                      width:  double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : _submit,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 20, height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                        label: Text(
                          _isSubmitting ? 'Mengirim...' : 'Submit Jawaban',
                          style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

      body: Stack(
        children: [
          // ── Konten utama ──────────────────────────────────────────────
          isResult
              ? _buildResultScreen()
              : _questions.isEmpty
                  ? const Center(
                      child: Text('Tidak ada soal dalam quiz ini'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 100),
                      itemCount: _questions.length,
                      itemBuilder: (_, i) =>
                          _buildQuestionCard(_questions[i], i + 1),
                    ),

          // ── Overlay submitting ────────────────────────────────────────
          if (_isSubmitting)
            Container(
              color: Colors.black.withValues(alpha: 0.45),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 28,
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 48),
                  decoration: BoxDecoration(
                    color:        Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: AppTheme.primary),
                      SizedBox(height: 20),
                      Text(
                        'Mengirim jawaban...',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize:   15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
