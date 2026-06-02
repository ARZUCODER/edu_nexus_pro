import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/encryption_service.dart';

// Events
abstract class TeacherQrEvent extends Equatable {
  const TeacherQrEvent();
  @override
  List<Object> get props => [];
}

class StartQrGeneration extends TeacherQrEvent {
  final String centerId;
  const StartQrGeneration(this.centerId);
}

class StopQrGeneration extends TeacherQrEvent {}

class _UpdateQrData extends TeacherQrEvent {
  final String encryptedData;
  const _UpdateQrData(this.encryptedData);
}

// States
class TeacherQrState extends Equatable {
  final String? qrData;
  final bool isGenerating;

  const TeacherQrState({this.qrData, this.isGenerating = false});

  @override
  List<Object?> get props => [qrData, isGenerating];
}

// BLoC
class TeacherQrBloc extends Bloc<TeacherQrEvent, TeacherQrState> {
  final EncryptionService encryptionService;
  Timer? _timer;
  final Uuid _uuid = const Uuid();

  TeacherQrBloc({required this.encryptionService}) : super(const TeacherQrState()) {
    on<StartQrGeneration>(_onStartQrGeneration);
    on<StopQrGeneration>(_onStopQrGeneration);
    on<_UpdateQrData>((event, emit) {
      emit(TeacherQrState(qrData: event.encryptedData, isGenerating: true));
    });
  }

  void _onStartQrGeneration(StartQrGeneration event, Emitter<TeacherQrState> emit) {
    _timer?.cancel();
    // Darhol birinchi kodni generatsiya qilamiz
    add(_UpdateQrData(_generateString(event.centerId)));

    // Har 5 soniyada yangilaymiz
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      add(_UpdateQrData(_generateString(event.centerId)));
    });
  }

  void _onStopQrGeneration(StopQrGeneration event, Emitter<TeacherQrState> emit) {
    _timer?.cancel();
    emit(const TeacherQrState(qrData: null, isGenerating: false));
  }

  String _generateString(String centerId) {
    final data = {
      'centerId': centerId,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'salt': _uuid.v4(), // Xavfsizlik uchun random string
    };
    return encryptionService.encryptData(data);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}