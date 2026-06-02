import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../branding/data/datasources/branding_remote_data_source.dart';
import '../../../branding/presentation/bloc/theme_bloc.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/models/user_model.dart';
import '../../domain/repositories/auth_repository.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object> get props => [];
}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  const LoginRequested({required this.email, required this.password});
  @override
  List<Object> get props => [email, password];
}

class LogoutRequested extends AuthEvent {}

class CheckAuthSession extends AuthEvent {} // Ilova ochilganda chaqiriladi

// States
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserModel user;
  const AuthAuthenticated(this.user);
  @override
  List<Object> get props => [user];
}

class AuthFailureState extends AuthState {
  final String message;
  const AuthFailureState(this.message);
  @override
  List<Object> get props => [message];
}

// BLoC Implementation
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  final AuthRemoteDataSource authRemoteDataSource; // Session check uchun to'g'ridan-to'g'ri chaqiramiz
  final BrandingRemoteDataSource brandingDataSource;
  final ThemeBloc themeBloc;
  final FirebaseAuth firebaseAuth;

  AuthBloc({
    required this.authRepository,
    required this.authRemoteDataSource,
    required this.brandingDataSource,
    required this.themeBloc,
    required this.firebaseAuth,
  }) : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<CheckAuthSession>(_onCheckAuthSession);
  }

  Future<void> _onCheckAuthSession(CheckAuthSession event, Emitter<AuthState> emit) async {
    final currentUser = firebaseAuth.currentUser;
    if (currentUser != null) {
      emit(AuthLoading());
      try {
        // 1. User Profilini olish
        final userModel = await authRemoteDataSource.getUserProfile(currentUser.uid);

        // 2. Markaz ma'lumotlarini olish va Theme ni yangilash
        final centerData = await brandingDataSource.getCenterDetails(userModel.centerId);
        themeBloc.add(UpdateThemeEvent(centerData));

        // 3. Authenticated holatiga o'tish
        emit(AuthAuthenticated(userModel));
      } catch (e) {
        // Agar xatolik bo'lsa (masalan user bazadan o'chirilgan bo'lsa), logout qilamiz
        await authRepository.logout();
        emit(const AuthFailureState("Session expired or invalid user data"));
      }
    } else {
      emit(AuthInitial());
    }
  }

  Future<void> _onLoginRequested(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    final result = await authRepository.loginAndFetchProfile(event.email, event.password);

    await result.fold(
          (failure) async {
        emit(AuthFailureState(failure.message));
      },
          (userModel) async {
        try {
          final centerData = await brandingDataSource.getCenterDetails(userModel.centerId);
          themeBloc.add(UpdateThemeEvent(centerData));
          emit(AuthAuthenticated(userModel));
        } catch (e) {
          emit(AuthFailureState("Center data load failed: ${e.toString()}"));
        }
      },
    );
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    await authRepository.logout();
    themeBloc.add(ResetThemeEvent());
    emit(AuthInitial());
  }
}