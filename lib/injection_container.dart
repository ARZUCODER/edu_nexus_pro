import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

// Features
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

import 'features/branding/data/datasources/branding_remote_data_source.dart';
import 'features/branding/presentation/bloc/theme_bloc.dart';

import 'features/attendance/data/repositories/attendance_repository_impl.dart';
import 'features/attendance/domain/repositories/attendance_repository.dart';
import 'features/attendance/teacher/bloc/teacher_qr_bloc.dart';
import 'features/attendance/student/bloc/student_scan_bloc.dart';
import 'features/attendance/student/bloc/skip_pass_cubit.dart';

import 'features/quiz/data/datasources/quiz_remote_data_source.dart';
import 'features/quiz/data/repositories/quiz_repository_impl.dart';
import 'features/quiz/domain/repositories/quiz_repository.dart';
import 'features/quiz/presentation/bloc/quiz_generator_bloc.dart';

// Services
import 'core/services/encryption_service.dart';
import 'core/services/location_service.dart';
import 'core/services/device_info_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! --- External Services (Firebase) ---
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;
  final functions = FirebaseFunctions.instance;

  sl.registerLazySingleton(() => auth);
  sl.registerLazySingleton(() => firestore);
  sl.registerLazySingleton(() => functions);

  //! --- Core Services ---
  sl.registerLazySingleton(() => EncryptionService());
  sl.registerLazySingleton(() => LocationService());
  sl.registerLazySingleton(() => DeviceInfoService());

  //! --- BRANDING FEATURE ---
  sl.registerFactory(() => ThemeBloc());
  sl.registerLazySingleton<BrandingRemoteDataSource>(
        () => BrandingRemoteDataSourceImpl(firestore: sl()),
  );

  //! --- AUTH FEATURE ---
  sl.registerLazySingleton<AuthRemoteDataSource>(
        () => AuthRemoteDataSourceImpl(firebaseAuth: sl(), firestore: sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerFactory(() => AuthBloc(
    authRepository: sl(),
    authRemoteDataSource: sl(), // Yangi qo'shildi (session check uchun)
    brandingDataSource: sl(),
    themeBloc: sl(),
    firebaseAuth: sl(),
  ));

  //! --- ATTENDANCE FEATURE ---
  sl.registerLazySingleton<AttendanceRepository>(
        () => AttendanceRepositoryImpl(
      firestore: sl(),
      encryptionService: sl(),
      locationService: sl(),
      deviceInfoService: sl(),
    ),
  );
  // Blocs & Cubits
  sl.registerFactory(() => TeacherQrBloc(encryptionService: sl()));
  sl.registerFactory(() => StudentScanBloc(repository: sl()));
  sl.registerFactory(() => SkipPassCubit(repository: sl()));

  //! --- QUIZ FEATURE (AI) ---
  sl.registerLazySingleton<QuizRemoteDataSource>(
        () => QuizRemoteDataSourceImpl(functions: sl(), firestore: sl()),
  );
  sl.registerLazySingleton<QuizRepository>(
        () => QuizRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerFactory(() => QuizGeneratorBloc(repository: sl()));
}