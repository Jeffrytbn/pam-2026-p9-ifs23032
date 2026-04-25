class ApiConstants {
  // ── Base URL ────────────────────────────────────────────────────────
  static const String baseUrl = "https://pam-p9-2026-ifs23032-be.jefftbn.fun:8080";

  // ── Auth ────────────────────────────────────────────────────────────
  static const String authLogin = "$baseUrl/auth/login";

  // ── Quizzes ─────────────────────────────────────────────────────────
  static const String quizzes  = "$baseUrl/quizzes";
  static const String generate = "$baseUrl/quizzes/generate";

  // Helper: detail & submit
  static String quizDetail(int id) => "$baseUrl/quizzes/$id";
  static String quizSubmit(int id) => "$baseUrl/quizzes/$id/submit";
}