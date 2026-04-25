import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../models/quiz_model.dart';
import 'auth_service.dart';

class QuizService {
  // ── Auth headers helper ──────────────────────────────────────────────
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ── Handle 401 ───────────────────────────────────────────────────────
  static void _check401(int statusCode) {
    if (statusCode == 401) {
      throw Exception('UNAUTHORIZED');  // ditangkap provider untuk redirect login
    }
  }

  // ── GET /quizzes?page=&per_page= ─────────────────────────────────────
  static Future<Map<String, dynamic>> getQuizzes({
    int page    = 1,
    int perPage = 10,
  }) async {
    final headers  = await _authHeaders();
    final uri      = Uri.parse(
      '${ApiConstants.quizzes}?page=$page&per_page=$perPage',
    );
    final response = await http.get(uri, headers: headers);

    _check401(response.statusCode);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(data['message'] ?? 'Failed to load quizzes');
    }
  }

  // ── POST /quizzes/generate ───────────────────────────────────────────
  static Future<Map<String, dynamic>> generateQuiz({
    required String topic,
    required String difficulty,
    required int    total,
  }) async {
    final headers  = await _authHeaders();
    final response = await http.post(
      Uri.parse(ApiConstants.generate),
      headers: headers,
      body: jsonEncode({
        'topic':      topic,
        'difficulty': difficulty,
        'total':      total,
      }),
    );

    _check401(response.statusCode);

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to generate quiz');
    }
  }

  // ── GET /quizzes/<id> ────────────────────────────────────────────────
  static Future<QuizModel> getQuizDetail(int id) async {
    final headers  = await _authHeaders();
    final response = await http.get(
      Uri.parse(ApiConstants.quizDetail(id)),
      headers: headers,
    );

    _check401(response.statusCode);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return QuizModel.fromJson(data);
    } else {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(data['message'] ?? 'Failed to load quiz detail');
    }
  }

  // ── POST /quizzes/<id>/submit ────────────────────────────────────────
  static Future<Map<String, dynamic>> submitQuiz({
    required int                  quizId,
    required Map<int, String>     answers,  // {question_id: "A"/"B"/"C"/"D"}
  }) async {
    final headers = await _authHeaders();

    final answerList = answers.entries
        .map((e) => {'question_id': e.key, 'answer': e.value})
        .toList();

    final response = await http.post(
      Uri.parse(ApiConstants.quizSubmit(quizId)),
      headers: headers,
      body: jsonEncode({'answers': answerList}),
    );

    _check401(response.statusCode);

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to submit quiz');
    }
  }
}
