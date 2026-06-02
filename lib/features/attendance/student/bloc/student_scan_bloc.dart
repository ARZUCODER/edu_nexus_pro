import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/repositories/attendance_repository.dart';

// Events
abstract class StudentScanEvent extends Equatable {
  const StudentScanEvent();
  @override
  List<Object> get props => [];
}

class ScanQrCode extends StudentScanEvent {
  final String rawQrData;
  final String studentId;
  final String centerId;

  const ScanQrCode({
    required this.rawQrData,
    required this.studentId,
    required this.centerId,
  });
}

// States
abstract class StudentScanState extends Equatable {
  const StudentScanState();
  @override
  List<Object> get props => [];
}

class StudentScanInitial extends StudentScanState {}

class StudentScanLoading extends StudentScanState {}

class StudentScanSuccess extends StudentScanState {}

class StudentScanFailure extends StudentScanState {
  final String message;
  const StudentScanFailure(this.message);
  @override
  List<Object> get props => [message];
}

// BLoC
class StudentScanBloc extends Bloc<StudentScanEvent, StudentScanState> {
  final AttendanceRepository repository;

  StudentScanBloc({required this.repository}) : super(StudentScanInitial()) {
    on<ScanQrCode>(_onScanQrCode);
  }

  Future<void> _onScanQrCode(ScanQrCode event, Emitter<StudentScanState> emit) async {
    emit(StudentScanLoading());

    final result = await repository.markAttendance(
      qrData: event.rawQrData,
      studentId: event.studentId,
      centerId: event.centerId,
    );

    result.fold(
          (failure) => emit(StudentScanFailure(failure.message)),
          (_) => emit(StudentScanSuccess()),
    );
  }
}