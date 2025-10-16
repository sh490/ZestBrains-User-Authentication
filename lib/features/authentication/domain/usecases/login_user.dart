import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:user_authentication/core/utils/device_utils.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUser implements UseCase<User, LoginParams> {
  final AuthRepository repository;

  LoginUser(this.repository);

  @override
  Future<Either<Failure, User>> call(LoginParams params) async {
    return await repository.login(
      email: params.email,
      password: params.password,
      deviceId: params.deviceId,
      deviceType: params.deviceType,
      deviceToken: params.deviceToken,
    );
  }
}

class LoginParams extends Equatable {
  final String email;
  final String password;
  final String deviceId;
  final String deviceType;
  final String deviceToken;

  const LoginParams({
    required this.email,
    required this.password,
    required this.deviceId,
    required this.deviceType,
    required this.deviceToken,
  });

  @override
  List<Object> get props => [email, password, deviceId, deviceType, deviceToken];

  /// Factory method to create dynamic login params
  static Future<LoginParams> create({
    required String email,
    required String password,
  }) async {
    final deviceId = await DeviceUtils.getDeviceId();
    final deviceType = DeviceUtils.getDeviceType();
    final deviceToken = await DeviceUtils.getDeviceToken();

    return LoginParams(
      email: email,
      password: password,
      deviceId: deviceId,
      deviceType: deviceType,
      deviceToken: deviceToken,
    );
  }
}