import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class SendOtpEvent extends AuthEvent {
  final String phoneNumber;
  const SendOtpEvent(this.phoneNumber);

  @override
  List<Object?> get props => [phoneNumber];
}

class SignUpEvent extends AuthEvent {
  final String name;
  final String phoneNumber;
  const SignUpEvent(this.name, this.phoneNumber);

  @override
  List<Object?> get props => [name, phoneNumber];
}

class VerifyOtpEvent extends AuthEvent {
  final String verificationId;
  final String? name;
  final String smsCode;
  const VerifyOtpEvent(this.verificationId, this.smsCode, {this.name});

  @override
  List<Object?> get props => [verificationId, smsCode, name];
}

class AuthResetEvent extends AuthEvent {
  const AuthResetEvent();

  @override
  List<Object?> get props => [];
}
