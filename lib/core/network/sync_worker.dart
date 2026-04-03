import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:workmanager/workmanager.dart';

import '../../features/users/data/datasources/user_local_datasource.dart';
import '../../features/users/data/datasources/user_remote_datasource.dart';
import '../../features/users/data/models/user_model.dart';
import '../../features/users/data/repositories/user_repository_impl.dart';
import '../../core/network/network_info.dart';
import '../../core/utils/constants.dart';

const String syncUsersTask = "syncUsersTask";

/// This runs in a BACKGROUND ISOLATE — do NOT use the main GetIt sl() instance.
/// It sets up only the minimal dependencies needed for syncing unsynced users.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != syncUsersTask) return true;

    try {
      // Initialize Hive in the background isolate
      await Hive.initFlutter();
      if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserModelAdapter());
      if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(UnsyncedUserAdapter());

      final userBox = await Hive.openBox<UserModel>(HiveConstants.usersBox);
      final unsyncedBox = await Hive.openBox<UnsyncedUser>(HiveConstants.unsyncedUsersBox);

      // Check if there is anything to sync
      if (unsyncedBox.isEmpty) return true;

      // Wire up only what is needed
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ));

      final networkInfo = NetworkInfoImpl(InternetConnectionChecker());
      final isConnected = await networkInfo.isConnected;
      if (!isConnected) return false; // trigger retry later

      final remoteDataSource = UserRemoteDataSourceImpl(dio);
      final localDataSource = UserLocalDataSourceImpl(userBox, unsyncedBox);

      final repository = UserRepositoryImpl(
        remoteDataSource: remoteDataSource,
        localDataSource: localDataSource,
        networkInfo: networkInfo,
      );

      final result = await repository.syncUnsyncedUsers();

      // Close boxes cleanly
      await userBox.close();
      await unsyncedBox.close();

      return result.isRight();
    } catch (e) {
      return false; // WorkManager will retry
    }
  });
}

class SyncManager {
  /// Register a periodic sync task (minimum 15 minutes on Android).
  static void registerSyncTask() {
    Workmanager().registerPeriodicTask(
      "sync_users_periodic",
      syncUsersTask,
      frequency: const Duration(minutes: 15),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }

  /// Trigger an immediate one-off sync (e.g. when network is restored).
  static void runImmediateSync() {
    Workmanager().registerOneOffTask(
      "sync_users_once",
      syncUsersTask,
      existingWorkPolicy: ExistingWorkPolicy.replace,
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }
}
