import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/http_client.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String email,
    required String password,
    required String deviceId,
    required String deviceType,
    required String deviceToken,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final HttpClient httpClient;

  AuthRemoteDataSourceImpl({required this.httpClient});

  @override
  Future<UserModel> login({
    required String email,
    required String password,
    required String deviceId,
    required String deviceType,
    required String deviceToken,
  }) async {
    try {
      final response = await httpClient.post(
        endpoint: ApiConstants.loginEndpoint,
        body: {
          'email': email,
          'password': password,
          'device_id': deviceId,
          'device_type': deviceType,
          'device_token': deviceToken,
        },
      );

      if (response['status'] == 200 || response['status'] == 201) {
        print('✅ Login successful!');

        // The entire response is the UserModel JSON
        // Parse it using UserModel.fromJson
        final userModel = UserModel.fromJson(response);

        print('👤 User ID: ${userModel.id}');
        print('📧 Email: ${userModel.email}');
        print('🔑 Token: ${userModel.token}');
        print('📱 Name: ${userModel.name}');

        return userModel;
      } else {
        throw ServerException(response['message'] ?? 'Login failed');
      }
    } on ServerException {
      rethrow;
    } on NetworkException {
      rethrow;
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }
}
