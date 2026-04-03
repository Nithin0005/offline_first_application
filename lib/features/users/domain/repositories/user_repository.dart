import 'package:dartz/dartz.dart';
import 'package:mybookingmv/core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<Either<Failure, List<UserEntity>>> getUsers(int page);
  Future<Either<Failure, void>> addUserOffline(String name, String job);
  Future<Either<Failure, void>> syncUnsyncedUsers();
}
