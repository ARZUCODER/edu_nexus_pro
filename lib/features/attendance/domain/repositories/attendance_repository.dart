import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';

abstract class AttendanceRepository {
  // Student uchun davomat qilish
  Future<Either<Failure, void>> markAttendance({
    required String qrData,
    required String studentId,
    required String centerId,
  });

  // Skip Pass (Sababli dars qoldirish) so'rovini yuborish
  Future<Either<Failure, void>> requestSkipPass({
    required String studentId,
    required String centerId,
    required String reason,
  });
}