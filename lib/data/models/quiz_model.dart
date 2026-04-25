import 'question_model.dart';

class QuizModel {
  final int              id;
  final String           topic;
  final String           difficulty;
  final int              totalQuestions;
  final String           createdAt;
  final List<QuestionModel> questions;

  QuizModel({
    required this.id,
    required this.topic,
    required this.difficulty,
    required this.totalQuestions,
    required this.createdAt,
    this.questions = const [],
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    // Parse optional questions list (dari GET /quizzes/<id>)
    List<QuestionModel> questionList = [];
    if (json['questions'] != null) {
      questionList = (json['questions'] as List)
          .map((q) => QuestionModel.fromJson(q as Map<String, dynamic>))
          .toList();
    }

    return QuizModel(
      id:             json['id']              as int,
      topic:          json['topic']           as String,
      difficulty:     json['difficulty']      as String,
      totalQuestions: json['total_questions'] as int,
      createdAt:      json['created_at']      as String,
      questions:      questionList,
    );
  }
}
