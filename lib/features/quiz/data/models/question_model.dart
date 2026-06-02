import 'package:equatable/equatable.dart';

class QuestionModel extends Equatable {
  final String questionText;
  final List<String> options;
  final int correctOptionIndex;

  const QuestionModel({
    required this.questionText,
    required this.options,
    required this.correctOptionIndex,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      questionText: json['questionText'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctOptionIndex: json['correctOptionIndex'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionText': questionText,
      'options': options,
      'correctOptionIndex': correctOptionIndex,
    };
  }

  @override
  List<Object?> get props => [questionText, options, correctOptionIndex];
}