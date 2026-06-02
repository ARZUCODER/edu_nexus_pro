import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/question_model.dart';
import '../../data/models/quiz_model.dart';
import '../../domain/repositories/quiz_repository.dart';

// Events
abstract class QuizGeneratorEvent extends Equatable {
  const QuizGeneratorEvent();
  @override
  List<Object> get props => [];
}

class GenerateQuizFromText extends QuizGeneratorEvent {
  final String text;
  const GenerateQuizFromText(this.text);
}

class SaveAndPublishQuiz extends QuizGeneratorEvent {
  final String topic;
  final String centerId;
  final String teacherId;
  final List<QuestionModel> questions;

  const SaveAndPublishQuiz({
    required this.topic,
    required this.centerId,
    required this.teacherId,
    required this.questions,
  });
}

// States
abstract class QuizGeneratorState extends Equatable {
  const QuizGeneratorState();
  @override
  List<Object> get props => [];
}

class QuizGeneratorInitial extends QuizGeneratorState {}

class QuizGeneratorLoading extends QuizGeneratorState {}

class QuizGeneratedSuccess extends QuizGeneratorState {
  final List<QuestionModel> questions;
  const QuizGeneratedSuccess(this.questions);
  @override
  List<Object> get props => [questions];
}

class QuizPublishedSuccess extends QuizGeneratorState {}

class QuizGeneratorFailure extends QuizGeneratorState {
  final String message;
  const QuizGeneratorFailure(this.message);
  @override
  List<Object> get props => [message];
}

// BLoC
class QuizGeneratorBloc extends Bloc<QuizGeneratorEvent, QuizGeneratorState> {
  final QuizRepository repository;

  QuizGeneratorBloc({required this.repository}) : super(QuizGeneratorInitial()) {
    on<GenerateQuizFromText>(_onGenerateQuiz);
    on<SaveAndPublishQuiz>(_onSaveQuiz);
  }

  Future<void> _onGenerateQuiz(GenerateQuizFromText event, Emitter<QuizGeneratorState> emit) async {
    emit(QuizGeneratorLoading());
    final result = await repository.generateQuiz(event.text);
    result.fold(
          (failure) => emit(QuizGeneratorFailure(failure.message)),
          (questions) => emit(QuizGeneratedSuccess(questions)),
    );
  }

  Future<void> _onSaveQuiz(SaveAndPublishQuiz event, Emitter<QuizGeneratorState> emit) async {
    emit(QuizGeneratorLoading());
    final quiz = QuizModel(
      centerId: event.centerId,
      teacherId: event.teacherId,
      topic: event.topic,
      questions: event.questions,
      createdAt: DateTime.now(),
      isPublished: true,
    );

    final result = await repository.publishQuiz(quiz);
    result.fold(
          (failure) => emit(QuizGeneratorFailure(failure.message)),
          (_) => emit(QuizPublishedSuccess()),
    );
  }
}