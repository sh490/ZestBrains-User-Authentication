import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_authentication/core/constants/app_constants.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/logout_user.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUser loginUser;
  final LogoutUser logoutUser;
  final GetCurrentUser getCurrentUser;

  AuthBloc({
    required this.loginUser,
    required this.logoutUser,
    required this.getCurrentUser,
  }) : super(AuthInitial()) {
    on<LoginRequestedEvent>(_onLoginRequested);
    on<LogoutRequestedEvent>(_onLogoutRequested);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
  }

  /// LOGIN EVENT HANDLER
  Future<void> _onLoginRequested(
      LoginRequestedEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    final result = await loginUser(event.params);

    await result.fold(
          (failure) async {
        print('Login failed: ${failure.message}');
        emit(AuthError(failure.message));
      },
          (user) async {
        print('Login successful - Saving user data...');

        try {
          final prefs = await SharedPreferences.getInstance();

          await prefs.setString(AppConstants.token, user.token ?? '');
          await prefs.setString(AppConstants.userId, user.id);
          await prefs.setString(AppConstants.userName, user.name);
          await prefs.setString(AppConstants.userEmail, user.email);

          if (user.firstName != null) {
            await prefs.setString(AppConstants.firstName, user.firstName!);
          }
          if (user.lastName != null) {
            await prefs.setString(AppConstants.lastName, user.lastName!);
          }
          if (user.mobile != null) {
            await prefs.setString(AppConstants.mobile, user.mobile!);
          }
          if (user.countryCode != null) {
            await prefs.setString(AppConstants.countryCode, user.countryCode!);
          }
          if (user.profilePicture != null) {
            await prefs.setString(AppConstants.profilePicture, user.profilePicture!);
          }

          emit(AuthAuthenticated(user));
        } catch (e) {
          emit(AuthError('Failed to save user data: $e'));
        }
      },
    );
  }


  /// LOGOUT EVENT HANDLER
  Future<void> _onLogoutRequested(
      LogoutRequestedEvent event,
      Emitter<AuthState> emit,
      ) async {

    emit(AuthLoading());

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear(); // Remove all user data

      final result = await logoutUser(NoParams());

      result.fold(
            (failure) {
          emit(AuthUnauthenticated());
        },
            (_) {
          emit(AuthUnauthenticated());
        },
      );

      print('═══════════════════════════════════════\n');
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }


  /// CHECK AUTH STATUS (used in SplashScreen)
  Future<void> _onCheckAuthStatus(
      CheckAuthStatusEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    // Add splash screen delay for branding
    await Future.delayed(const Duration(seconds: 2));

    try {
      final prefs = await SharedPreferences.getInstance();

      // Check for token
      final token = prefs.getString(AppConstants.token);
      final userId = prefs.getString(AppConstants.userId);

      if (token != null && token.isNotEmpty && userId != null && userId.isNotEmpty) {
        print('Valid session found - Reconstructing user...');

        // Reconstruct user from stored data
        final user = User(
          id: userId,
          name: prefs.getString(AppConstants.userName) ?? 'Guest',
          email: prefs.getString(AppConstants.userEmail) ?? '',
          token: token,
          firstName: prefs.getString(AppConstants.firstName),
          lastName: prefs.getString(AppConstants.lastName),
          mobile: prefs.getString(AppConstants.mobile),
          countryCode: prefs.getString(AppConstants.countryCode),
          profilePicture: prefs.getString(AppConstants.profilePicture),
        );

        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }
}
