import 'package:equatable/equatable.dart';

import '../../domain/usecases/login_user.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

class LoginRequestedEvent extends AuthEvent {
  final LoginParams params; // now we pass the whole object

  const LoginRequestedEvent({required this.params});

  @override
  List<Object> get props => [params];
}

class LogoutRequestedEvent extends AuthEvent {}

class CheckAuthStatusEvent extends AuthEvent {}