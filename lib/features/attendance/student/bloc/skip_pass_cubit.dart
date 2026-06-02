import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/attendance_repository.dart';

class SkipPassCubit extends Cubit<bool?> {
  final AttendanceRepository repository;

  // State: null = initial, false = loading, true = success
  // Agar xatolik bo'lsa state yana null ga qaytadi (UI da snackbar ko'rsatish uchun)
  SkipPassCubit({required this.repository}) : super(null);

  Future<void> requestSkip(String studentId, String centerId, String reason) async {
    emit(false); // Loading holati

    final result = await repository.requestSkipPass(
        studentId: studentId,
        centerId: centerId,
        reason: reason
    );

    result.fold(
          (failure) => emit(null), // Xatolik bo'ldi
          (success) => emit(true), // Muvaffaqiyatli
    );
  }
}