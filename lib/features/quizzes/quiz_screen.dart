import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_notifier.dart';
import '../../providers/auth_provider.dart';
import '../../providers/quiz_provider.dart';
import '../auth/login_screen.dart';
import 'quiz_detail_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final ScrollController _scrollCtrl = ScrollController();

  // ── Difficulty options ───────────────────────────────────────────────
  static const _difficulties = ['easy', 'medium', 'hard'];

  static const _difficultyColor = {
    'easy':   Color(0xFF10B981),   // green
    'medium': Color(0xFFF59E0B),   // amber
    'hard':   Color(0xFFEF4444),   // red
  };

  static const _difficultyIcon = {
    'easy':   Icons.sentiment_satisfied_alt,
    'medium': Icons.sentiment_neutral,
    'hard':   Icons.sentiment_very_dissatisfied,
  };

  @override
  void initState() {
    super.initState();

    // Fetch pertama kali
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchMore();
    });

    // Infinite scroll listener
    _scrollCtrl.addListener(() {
      if (_scrollCtrl.position.pixels >=
          _scrollCtrl.position.maxScrollExtent - 100) {
        _fetchMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _fetchMore() {
    context.read<QuizProvider>().fetchQuizzes(
      onUnauthorized: _redirectToLogin,
    );
  }

  void _redirectToLogin() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sesi habis, silakan login kembali'),
        backgroundColor: Colors.red,
      ),
    );
    context.read<AuthProvider>().logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('dd MMM yyyy, HH:mm').format(dt);
    } catch (_) {
      return raw;
    }
  }

  // ── Generate Dialog ──────────────────────────────────────────────────
  void _showGenerateDialog() {
    final topicCtrl = TextEditingController();
    final totalCtrl = TextEditingController(text: '5');
    String selectedDifficulty = 'medium';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return Consumer<QuizProvider>(
          builder: (ctx, provider, _) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Row(
                children: [
                  Icon(Icons.auto_awesome, color: AppTheme.primary),
                  SizedBox(width: 8),
                  Text('Generate Quiz'),
                ],
              ),
              content: StatefulBuilder(
                builder: (ctx2, setLocal) {
                  return SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── Topic ──────────────────────────────────────
                        TextField(
                          controller: topicCtrl,
                          enabled: !provider.isGenerating,
                          decoration: InputDecoration(
                            labelText: 'Topik Quiz',
                            hintText:  'Contoh: Object Oriented Programming',
                            prefixIcon: const Icon(Icons.topic_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ── Difficulty Dropdown ────────────────────────
                        DropdownButtonFormField<String>(
                          value: selectedDifficulty,
                          decoration: InputDecoration(
                            labelText: 'Tingkat Kesulitan',
                            prefixIcon: Icon(
                              _difficultyIcon[selectedDifficulty],
                              color: _difficultyColor[selectedDifficulty],
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: _difficulties
                              .map((d) => DropdownMenuItem(
                                    value: d,
                                    child: Row(
                                      children: [
                                        Icon(
                                          _difficultyIcon[d],
                                          color: _difficultyColor[d],
                                          size: 18,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          d[0].toUpperCase() + d.substring(1),
                                        ),
                                      ],
                                    ),
                                  ))
                              .toList(),
                          onChanged: provider.isGenerating
                              ? null
                              : (v) => setLocal(
                                    () => selectedDifficulty = v!,
                                  ),
                        ),

                        const SizedBox(height: 16),

                        // ── Total ──────────────────────────────────────
                        TextField(
                          controller: totalCtrl,
                          keyboardType: TextInputType.number,
                          enabled: !provider.isGenerating,
                          decoration: InputDecoration(
                            labelText: 'Jumlah Soal (1–10)',
                            hintText:  '5',
                            prefixIcon: const Icon(Icons.format_list_numbered),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),

                        // ── Error message ──────────────────────────────
                        if (provider.errorMessage != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color:        Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Text(
                              provider.errorMessage!,
                              style: TextStyle(
                                color:    Colors.red.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
              actions: [
                // ── Cancel ─────────────────────────────────────────────
                TextButton(
                  onPressed: provider.isGenerating
                      ? null
                      : () => Navigator.pop(dialogCtx),
                  child: const Text('Batal'),
                ),

                // ── Generate ───────────────────────────────────────────
                ElevatedButton(
                  onPressed: provider.isGenerating
                      ? null
                      : () async {
                          final topic = topicCtrl.text.trim();
                          if (topic.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Topik tidak boleh kosong'),
                              ),
                            );
                            return;
                          }

                          final total = int.tryParse(totalCtrl.text) ?? 5;

                          final ok = await provider.generateQuiz(
                            topic:      topic,
                            difficulty: selectedDifficulty,
                            total:      total,
                            onUnauthorized: _redirectToLogin,
                          );

                          if (!dialogCtx.mounted) return;
                          if (ok) Navigator.pop(dialogCtx);
                        },
                  child: provider.isGenerating
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18, height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text('Generating...'),
                          ],
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_awesome, size: 18),
                            SizedBox(width: 8),
                            Text('Generate'),
                          ],
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ── Shimmer loading card ─────────────────────────────────────────────
  Widget _buildShimmerCard() {
    return Shimmer.fromColors(
      baseColor:      Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        margin:  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        height:  110,
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // ── Quiz Card ────────────────────────────────────────────────────────
  Widget _buildQuizCard(quiz, int index) {
    final diffColor = _difficultyColor[quiz.difficulty] ?? AppTheme.primary;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QuizDetailScreen(quizId: quiz.id),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [AppTheme.primary, AppTheme.secondary],
            begin: Alignment.topLeft,
            end:   Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color:      AppTheme.primary.withValues(alpha: 0.35),
              blurRadius: 14,
              offset:     const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ─────────────────────────────────────────────
              Row(
                children: [
                  Text(
                    '#$index',
                    style: const TextStyle(
                      color:      Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize:   13,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(quiz.createdAt),
                    style: const TextStyle(
                      color:    Colors.white60,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ── Topic ───────────────────────────────────────────────
              Text(
                quiz.topic,
                style: const TextStyle(
                  color:      Colors.white,
                  fontSize:   17,
                  fontWeight: FontWeight.bold,
                  height:     1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              // ── Chips ───────────────────────────────────────────────
              Row(
                children: [
                  // Difficulty chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color:        Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _difficultyIcon[quiz.difficulty],
                          size:  13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          quiz.difficulty.toUpperCase(),
                          style: const TextStyle(
                            color:      Colors.white,
                            fontSize:   11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Total soal chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color:        Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.quiz_outlined,
                          size:  13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${quiz.totalQuestions} soal',
                          style: const TextStyle(
                            color:      Colors.white,
                            fontSize:   11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Arrow
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white54,
                    size:  14,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();
    final auth     = context.watch<AuthProvider>();
    final theme    = context.watch<ThemeNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AI Quiz Generator',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          // ── Username badge ────────────────────────────────────────────
          if (auth.user != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color:        AppTheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    auth.user!.username,
                    style: const TextStyle(
                      fontSize:   13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

          // ── Dark mode toggle ──────────────────────────────────────────
          IconButton(
            icon: Icon(theme.isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Toggle tema',
            onPressed: theme.toggleTheme,
          ),

          // ── Logout ────────────────────────────────────────────────────
          PopupMenuButton<String>(
            onSelected: (val) async {
              if (val == 'logout') {
                await context.read<AuthProvider>().logout();
                if (!mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 10),
                    Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showGenerateDialog,
        icon:       const Icon(Icons.auto_awesome),
        label:      const Text(
          'Generate Quiz',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),

      body: Stack(
        children: [
          // ── Quiz list ─────────────────────────────────────────────────
          RefreshIndicator(
            onRefresh: () => context.read<QuizProvider>().refreshQuizzes(
              onUnauthorized: _redirectToLogin,
            ),
            child: provider.quizzes.isEmpty && provider.isLoading
                // ── Shimmer saat pertama load ──────────────────────────
                ? ListView.builder(
                    itemCount: 6,
                    itemBuilder: (_, __) => _buildShimmerCard(),
                  )
                : provider.quizzes.isEmpty && !provider.isLoading
                    // ── Empty state ────────────────────────────────────
                    ? ListView(
                        children: [
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.6,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.quiz_outlined,
                                  size:  72,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Belum ada quiz',
                                  style: TextStyle(
                                    fontSize:   18,
                                    fontWeight: FontWeight.bold,
                                    color:      Colors.grey.shade500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap tombol Generate untuk membuat quiz baru',
                                  style: TextStyle(
                                    color:    Colors.grey.shade400,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    // ── Quiz cards ─────────────────────────────────────
                    : ListView.builder(
                        controller:  _scrollCtrl,
                        padding: const EdgeInsets.only(
                          top: 8, bottom: 120,
                        ),
                        itemCount: provider.quizzes.length + 1,
                        itemBuilder: (ctx, i) {
                          if (i < provider.quizzes.length) {
                            return _buildQuizCard(
                              provider.quizzes[i],
                              i + 1,
                            );
                          }

                          // ── Load more indicator ──────────────────────
                          if (provider.isLoading) {
                            return const Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  CircularProgressIndicator(),
                                  SizedBox(height: 8),
                                  Text('Memuat lebih banyak...'),
                                ],
                              ),
                            );
                          }

                          if (!provider.hasMore) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  '— Semua ${provider.quizzes.length} quiz ditampilkan —',
                                  style: TextStyle(
                                    color:    Colors.grey.shade400,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          }

                          return const SizedBox.shrink();
                        },
                      ),
          ),

          // ── Overlay generating ────────────────────────────────────────
          if (provider.isGenerating)
            Container(
              color: Colors.black.withValues(alpha: 0.55),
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
                        'AI sedang membuat quiz...',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize:   15,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Mohon tunggu sebentar',
                        style: TextStyle(fontSize: 13),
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
