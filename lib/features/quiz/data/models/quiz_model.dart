import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'question_model.dart';

class QuizModel extends Equatable {
  final String? id;
  final String centerId;
  final String teacherId;
  final String topic;
  final List<QuestionModel> questions;
  final DateTime createdAt;
  final bool isPublished;

  const QuizModel({
    this.id,
    required this.centerId,
    required this.teacherId,
    required this.topic,
    required this.questions,
    required this.createdAt,
    this.isPublished = false,
  });

  factory QuizModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return QuizModel(
      id: snap.id,
      centerId: data['centerId'] ?? '',
      teacherId: data['teacherId'] ?? '',
      topic: data['topic'] ?? '',
      questions: (data['questions'] as List<dynamic>?)
          ?.map((e) => QuestionModel.fromJson(e))
          .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isPublished: data['isPublished'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'centerId': centerId,
      'teacherId': teacherId,
      'topic': topic,
      'questions': questions.map((q) => q.toJson()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'isPublished': isPublished,
    };
  }

  @override
  List<Object?> get props => [id, centerId, teacherId, topic, questions, isPublished];
}