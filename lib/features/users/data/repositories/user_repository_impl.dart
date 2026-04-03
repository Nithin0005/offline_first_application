import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_local_datasource.dart';
import '../datasources/user_remote_datasource.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;
  final UserLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  UserRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<UserEntity>>> getUsers(int page) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteUsers = await remoteDataSource.getUsers(page);
        await localDataSource.cacheUsers(remoteUsers, page == 1);
        return Right(remoteUsers);
      } catch (e) {
        return const Left(ServerFailure());
      }
    } else {
      try {
        final localUsers = await localDataSource.getCachedUsers();
        if (localUsers.isNotEmpty) {
          return Right(localUsers);
        } else {
          return const Left(NetworkFailure());
        }
      } catch (e) {
        return const Left(CacheFailure());
      }
    }
  }

  @override
  Future<Either<Failure, void>> addUserOffline(String name, String job) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.addUser(name, job);
        return const Right(null);
      } catch (e) {
        // Fallback to local storage on API failure
        await localDataSource.saveUnsyncedUser(name, job);
        return const Right(null);
      }
    } else {
      await localDataSource.saveUnsyncedUser(name, job);
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, void>> syncUnsyncedUsers() async {
    if (await networkInfo.isConnected) {
      final unsyncedUsers = await localDataSource.getUnsyncedUsers();
      if (unsyncedUsers.isEmpty) return const Right(null);

      try {
        for (var user in unsyncedUsers) {
          await remoteDataSource.addUser(user.name, user.job);
        }
        await localDataSource.clearUnsyncedUsers();
        return const Right(null);
      } catch (e) {
        return const Left(ServerFailure());
      }
    } else {
      return const Left(NetworkFailure());
    }
  }
}
