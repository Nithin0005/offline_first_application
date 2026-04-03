import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import 'core/network/network_info.dart';
import 'core/network/dio_interceptor.dart';
import 'core/utils/constants.dart';
import 'features/movies/data/datasources/movie_local_datasource.dart';
import 'features/movies/data/datasources/movie_remote_datasource.dart';
import 'features/movies/data/models/movie_model.dart';
import 'features/movies/data/repositories/movie_repository_impl.dart';
import 'features/movies/domain/repositories/movie_repository.dart';
import 'features/users/data/datasources/user_local_datasource.dart';
import 'features/users/data/datasources/user_remote_datasource.dart';
import 'features/users/data/models/user_model.dart';
import 'features/users/data/repositories/user_repository_impl.dart';
import 'features/users/domain/repositories/user_repository.dart';
import 'features/movies/domain/usecases/movie_usecases.dart';
import 'features/users/domain/usecases/add_user.dart';
import 'features/users/domain/usecases/get_users.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Guard: skip if already initialized (e.g. background isolate calling init again)
  if (sl.isRegistered<NetworkInfo>()) return;

  //! Features - Users
  sl.registerLazySingleton(() => GetUsersUseCase(sl()));
  sl.registerLazySingleton(() => AddUserUseCase(sl()));

  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<UserLocalDataSource>(
    () => UserLocalDataSourceImpl(sl(), sl()),
  );

  //! Features - Movies
  sl.registerLazySingleton(() => GetTrendingMoviesUseCase(sl()));
  sl.registerLazySingleton(() => ToggleBookmarkUseCase(sl()));
  sl.registerLazySingleton(() => GetBookmarksUseCase(sl()));

  sl.registerLazySingleton<MovieRepository>(
    () => MovieRepositoryImpl(
      remote: sl(),
      local: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton<MovieRemoteDataSource>(
    () => MovieRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<MovieLocalDataSource>(
    () => MovieLocalDataSourceImpl(sl()),
  );

  //! Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  //! External - Hive
  await Hive.initFlutter();

  // Safe adapter registration — skip if already registered
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserModelAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(UnsyncedUserAdapter());
  if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(MovieModelAdapter());

  final userBox = await Hive.openBox<UserModel>(HiveConstants.usersBox);
  final unsyncedUserBox = await Hive.openBox<UnsyncedUser>(HiveConstants.unsyncedUsersBox);
  final bookmarkBox = await Hive.openBox<MovieModel>(HiveConstants.bookmarksBox);

  sl.registerLazySingleton(() => userBox);
  sl.registerLazySingleton(() => unsyncedUserBox);
  sl.registerLazySingleton(() => bookmarkBox);

  //! External - Dio
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));
  // Random failure interceptor is DISABLED by default
  dio.interceptors.add(RandomFailureInterceptor(enabled: false));
  dio.interceptors.add(RetryInterceptor(dio: dio));
  sl.registerLazySingleton(() => dio);

  //! External - Network checker
  sl.registerLazySingleton(() => InternetConnectionChecker());
}
