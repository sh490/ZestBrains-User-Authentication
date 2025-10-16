import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? profilePicture;
  final String? token;
  final String? firstName;
  final String? lastName;
  final String? mobile;
  final String? countryCode;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.profilePicture,
    this.token,
    this.firstName,
    this.lastName,
    this.mobile,
    this.countryCode,
  });

  @override
  List<Object?> get props => [
    id,
    email,
    name,
    profilePicture,
    token,
    firstName,
    lastName,
    mobile,
    countryCode,
  ];
}
