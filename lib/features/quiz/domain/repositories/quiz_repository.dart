import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../data/models/question_model.dart';
import '../../data/models/quiz_model.dart';

abstract class QuizRepository {
  Future<Either<Failure, List<QuestionModel>>> generateQuiz(String text);
  Future<Either<Failure, void>> publishQuiz(QuizModel quiz);
}