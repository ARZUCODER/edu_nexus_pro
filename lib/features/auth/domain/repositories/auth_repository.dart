import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../data/models/user_model.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserModel>> loginAndFetchProfile(String email, String password);
  Future<Either<Failure, void>> logout();
}