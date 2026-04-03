import 'package:hive/hive.dart';
import '../../../../core/utils/constants.dart';
import '../models/user_model.dart';

abstract class UserLocalDataSource {
  Future<void> cacheUsers(List<UserModel> users, bool clear);
  Future<List<UserModel>> getCachedUsers();
  Future<void> saveUnsyncedUser(String name, String job);
  Future<List<UnsyncedUser>> getUnsyncedUsers();
  Future<void> clearUnsyncedUsers();
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  final Box<UserModel> userBox;
  final Box<UnsyncedUser> unsyncedUserBox;

  UserLocalDataSourceImpl(this.userBox, this.unsyncedUserBox);

  @override
  Future<void> cacheUsers(List<UserModel> users, bool clear) async {
    if (clear) await userBox.clear();
    await userBox.addAll(users);
  }

  @override
  Future<List<UserModel>> getCachedUsers() async {
    return userBox.values.toList();
  }

  @override
  Future<void> saveUnsyncedUser(String name, String job) async {
    final user = UnsyncedUser(name: name, job: job, createdAt: DateTime.now());
    await unsyncedUserBox.add(user);
  }

  @override
  Future<List<UnsyncedUser>> getUnsyncedUsers() async {
    return unsyncedUserBox.values.toList();
  }

  @override
  Future<void> clearUnsyncedUsers() async {
    await unsyncedUserBox.clear();
  }
}
