import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../../../../core/constants/firebase_paths.dart';
import '../../../../core/errors/failures.dart';
import '../models/quiz_model.dart';
import '../models/question_model.dart';

abstract class QuizRemoteDataSource {
  Future<List<QuestionModel>> generateQuizWithAI(String text);
  Future<void> saveQuiz(QuizModel quiz);
}

class QuizRemoteDataSourceImpl implements QuizRemoteDataSource {
  final FirebaseFunctions functions;
  final FirebaseFirestore firestore;

  QuizRemoteDataSourceImpl({
    required this.functions,
    required this.firestore,
  });

  @override
  Future<List<QuestionModel>> generateQuizWithAI(String text) async {
    try {
      final callable = functions.httpsCallable('generateQuizFromText');
      final result = await callable.call(<String, dynamic>{
        'text': text,
        'difficulty': 'medium',
        'questionCount': 10,
      });

      final List<dynamic> data = result.data['questions'];
      return data.map((json) => QuestionModel.fromJson(Map<String, dynamic>.from(json))).toList();
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> saveQuiz(QuizModel quiz) async {
    try {
      await firestore.collection(FirebasePaths.quizzes).add(quiz.toJson());
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}