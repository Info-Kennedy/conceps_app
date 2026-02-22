import 'package:conceps/src/auth/bloc/auth_event.dart';
import 'package:conceps/src/auth/bloc/auth_state.dart';
import 'package:conceps/src/auth/repo/auth_repo.dart';
import 'package:conceps/src/common/services/firestore_service.dart';
import 'package:conceps/src/common/services/error_mapper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepo repository;

  AuthBloc({required this.repository}) : super(const AuthInitial()) {
    on<AuthResetEvent>((event, emit) => emit(const AuthInitial()));

    on<SendOtpEvent>((event, emit) async {
      emit(const AuthLoading());
      await _verifyPhone(event.phoneNumber);
    });

    on<SignUpEvent>((event, emit) async {
      emit(const AuthLoading());
      await _verifyPhone(event.phoneNumber);
    });

    on<VerifyOtpEvent>((event, emit) async {
      emit(const AuthLoading());
      try {
        final credential = PhoneAuthProvider.credential(
          verificationId: event.verificationId,
          smsCode: event.smsCode,
        );
        final result = await repository.signInWithCredential(credential);
        if (result.user != null) {
          final firestore = FirestoreService();
          final userExists = await firestore.checkUserExists(result.user!.uid);

          if (!userExists || event.name != null) {
            await firestore.saveUserProfile(result.user!.uid, {
              if (event.name != null)
                'name': event.name
              else if (!userExists)
                'name': 'Gamer',
              'phone': result.user!.phoneNumber,
              'updatedAt': DateTime.now().toIso8601String(),
              if (!userExists) 'createdAt': DateTime.now().toIso8601String(),
            });
          }

          emit(AuthSuccess(result.user!));
        } else {
          emit(const AuthError('Authentication failed. Please try again.'));
        }
      } catch (e) {
        emit(AuthError(ErrorMapper.map(e)));
      }
    });

    on<_InternalOtpSentEvent>(
      (event, emit) =>
          emit(OtpSentState(event.verificationId, event.phoneNumber)),
    );
    on<_InternalAuthSuccessEvent>((event, emit) async {
      emit(AuthSuccess(event.user));
    });
    on<_InternalAuthErrorEvent>(
      (event, emit) => emit(AuthError(ErrorMapper.map(event.error))),
    );
  }

  Future<void> _verifyPhone(String phoneNumber) async {
    try {
      await repository.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          final result = await repository.signInWithCredential(credential);
          if (result.user != null) {
            add(_InternalAuthSuccessEvent(result.user!));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          add(_InternalAuthErrorEvent(e));
        },
        codeSent: (String verificationId, int? resendToken) {
          add(_InternalOtpSentEvent(verificationId, phoneNumber));
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } catch (e) {
      add(_InternalAuthErrorEvent(e));
    }
  }
}

class _InternalOtpSentEvent extends AuthEvent {
  final String verificationId;
  final String phoneNumber;
  const _InternalOtpSentEvent(this.verificationId, this.phoneNumber);

  @override
  List<Object?> get props => [verificationId, phoneNumber];
}

class _InternalAuthSuccessEvent extends AuthEvent {
  final User user;
  const _InternalAuthSuccessEvent(this.user);

  @override
  List<Object?> get props => [user.uid];
}

class _InternalAuthErrorEvent extends AuthEvent {
  final Object error;
  const _InternalAuthErrorEvent(this.error);

  @override
  List<Object?> get props => [error.toString()];
}
