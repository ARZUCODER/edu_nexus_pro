import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/constants/firebase_paths.dart';
import '../../../auth/data/models/user_model.dart';

// Events
abstract class AdminUsersEvent extends Equatable {
  const AdminUsersEvent();
  @override
  List<Object> get props => [];
}

class LoadCenterUsers extends AdminUsersEvent {
  final String centerId;
  const LoadCenterUsers(this.centerId);
}

// States
abstract class AdminUsersState extends Equatable {
  const AdminUsersState();
  @override
  List<Object> get props => [];
}

class AdminUsersInitial extends AdminUsersState {}
class AdminUsersLoading extends AdminUsersState {}
class AdminUsersLoaded extends AdminUsersState {
  final List<UserModel> teachers;
  final List<UserModel> students;

  const AdminUsersLoaded({required this.teachers, required this.students});
  @override
  List<Object> get props => [teachers, students];
}
class AdminUsersError extends AdminUsersState {
  final String message;
  const AdminUsersError(this.message);
}

// BLoC
class AdminUsersBloc extends Bloc<AdminUsersEvent, AdminUsersState> {
  final FirebaseFirestore firestore;

  AdminUsersBloc({required this.firestore}) : super(AdminUsersInitial()) {
    on<LoadCenterUsers>(_onLoadCenterUsers);
  }

  Future<void> _onLoadCenterUsers(LoadCenterUsers event, Emitter<AdminUsersState> emit) async {
    emit(AdminUsersLoading());
    try {
      final querySnapshot = await firestore
          .collection(FirebasePaths.users)
          .where('centerId', isEqualTo: event.centerId)
          .get();

      final allUsers = querySnapshot.docs.map((doc) => UserModel.fromSnapshot(doc)).toList();

      final teachers = allUsers.where((u) => u.role == 'teacher').toList();
      final students = allUsers.where((u) => u.role == 'student').toList();

      emit(AdminUsersLoaded(teachers: teachers, students: students));
    } catch (e) {
      emit(AdminUsersError(e.toString()));
    }
  }
}