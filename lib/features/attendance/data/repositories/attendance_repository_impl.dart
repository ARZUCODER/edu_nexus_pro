import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/constants/firebase_paths.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/device_info_service.dart';
import '../../../../core/services/encryption_service.dart';
import '../../../../core/services/location_service.dart';
import '../../domain/repositories/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final FirebaseFirestore firestore;
  final EncryptionService encryptionService;
  final LocationService locationService;
  final DeviceInfoService deviceInfoService;

  AttendanceRepositoryImpl({
    required this.firestore,
    required this.encryptionService,
    required this.locationService,
    required this.deviceInfoService,
  });

  @override
  Future<Either<Failure, void>> markAttendance({
    required String qrData,
    required String studentId,
    required String centerId,
  }) async {
    try {
      // 1. Decrypt
      final Map<String, dynamic> data;
      try {
        data = encryptionService.decryptData(qrData);
      } catch (e) {
        return const Left(AuthFailure("QR kod yaroqsiz yoki soxta!"));
      }

      // 2. Center Check
      if (data['centerId'] != centerId) {
        return const Left(AuthFailure("Bu QR kod boshqa o'quv markaziga tegishli!"));
      }

      // 3. Time Check (10 sec limit)
      final int qrTimestamp = data['timestamp'];
      final int currentTimestamp = DateTime.now().millisecondsSinceEpoch;
      if ((currentTimestamp - qrTimestamp).abs() > 10000) {
        return const Left(AuthFailure("QR kod muddati eskirgan. Qaytadan skaner qiling."));
      }

      // 4. Device ID Check
      final String currentDeviceId = await deviceInfoService.getDeviceId();
      final userDoc = await firestore.collection(FirebasePaths.users).doc(studentId).get();

      String? registeredDeviceId = userDoc.data()?['deviceId'];

      if (registeredDeviceId == null) {
        await firestore.collection(FirebasePaths.users).doc(studentId).update({
          'deviceId': currentDeviceId,
        });
      } else if (registeredDeviceId != currentDeviceId) {
        return const Left(AuthFailure("Siz faqat o'zingizning telefoningizdan davomat qilishingiz mumkin!"));
      }

      // 5. Geo-Fencing
      final centerDoc = await firestore.collection(FirebasePaths.centers).doc(centerId).get();
      final centerData = centerDoc.data();

      if (centerData != null && centerData.containsKey('location')) {
        final GeoPoint centerGeo = centerData['location'];
        final currentPosition = await locationService.getCurrentLocation();

        final distance = locationService.calculateDistanceInMeters(
          currentPosition.latitude,
          currentPosition.longitude,
          centerGeo.latitude,
          centerGeo.longitude,
        );

        if (distance > 50) {
          return const Left(AuthFailure("Siz o'quv markazidan uzoqdasiz. Iltimos, markaz hududiga kiring."));
        }
      }

      // 6. Write to DB
      final today = DateTime.now().toString().split(' ')[0];
      final logId = "${studentId}_$today";

      await firestore.collection(FirebasePaths.attendanceLogs).doc(logId).set({
        'studentId': studentId,
        'centerId': centerId,
        'date': today,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'present',
        'geoVerified': true,
        'deviceId': currentDeviceId,
      });

      return const Right(null);

    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> requestSkipPass({
    required String studentId,
    required String centerId,
    required String reason,
  }) async {
    try {
      final userRef = firestore.collection(FirebasePaths.users).doc(studentId);
      final userSnap = await userRef.get();
      final userData = userSnap.data();

      if (userData == null) return const Left(AuthFailure("User topilmadi"));

      final int currentPasses = userData['skipPasses'] ?? 0;

      if (currentPasses <= 0) {
        return const Left(AuthFailure("Sizda 'Skip Pass' qolmagan! Admin bilan bog'laning."));
      }

      await firestore.runTransaction((transaction) async {
        transaction.update(userRef, {
          'skipPasses': FieldValue.increment(-1),
        });

        final today = DateTime.now().toString().split(' ')[0];
        final logRef = firestore.collection(FirebasePaths.attendanceLogs).doc("${studentId}_$today");

        transaction.set(logRef, {
          'studentId': studentId,
          'centerId': centerId,
          'date': today,
          'timestamp': FieldValue.serverTimestamp(),
          'status': 'excused',
          'reason': reason,
          'geoVerified': false,
        });
      });

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}