import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/constants.dart';
import '../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<List<UserModel>> getUsers(int page);
  Future<void> addUser(String name, String job);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final Dio dio;

  UserRemoteDataSourceImpl(this.dio);

  @override
  Future<List<UserModel>> getUsers(int page) async {
    try {
      final response = await dio.get(
        '${ApiConstants.reqresBaseUrl}/users?api_key=${ApiConstants.tmdbApiKey}',
        queryParameters: {'page': page},
      );

      if (response.statusCode == 200) {
        final List results = response.data['data'];
        return results.map((json) => UserModel.fromJson(json)).toList();
      } else {
        throw ServerException('Failed to load users');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Unknown Server Error');
    }
  }

  @override
  Future<void> addUser(String name, String job) async {
    try {
      final response = await dio.post(
        '${ApiConstants.reqresBaseUrl}/users?api_key=${ApiConstants.tmdbApiKey}',
        data: {'name': name, 'job': job},
      );
      print("Response Data: " + response.data.toString());

      if (response.statusCode != 201) {
        throw ServerException('Failed to add user');
      }
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Unknown Server Error');
    }
  }
}
