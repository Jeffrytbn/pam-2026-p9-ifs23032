class QuestionModel {
  final int    id;
  final String questionText;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String correctAnswer;
  final String explanation;

  QuestionModel({
    required this.id,
    required this.questionText,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.correctAnswer,
    required this.explanation,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id:            json['id']             as int,
      questionText:  json['question_text']  as String,
      optionA:       json['option_a']       as String,
      optionB:       json['option_b']       as String,
      optionC:       json['option_c']       as String,
      optionD:       json['option_d']       as String,
      correctAnswer: json['correct_answer'] as String,
      explanation:   json['explanation']    as String? ?? '',
    );
  }

  /// Helper: kembalikan teks opsi berdasarkan huruf A/B/C/D
  String getOptionText(String letter) {
    switch (letter.toUpperCase()) {
      case 'A': return optionA;
      case 'B': return optionB;
      case 'C': return optionC;
      case 'D': return optionD;
      default:  return '';
    }
  }
}
