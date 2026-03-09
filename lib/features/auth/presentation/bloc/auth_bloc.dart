import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    // 1. Checks if user is already logged in on app start
    on<CheckAuthStatus>((event, emit) async {
      emit(AuthLoading());
      final result = await authRepository.getCurrentUser();
      result.fold(
        (failure) => emit(Unauthenticated()),
        (user) =>
            user != null ? emit(Authenticated(user)) : emit(Unauthenticated()),
      );
    });

    // 2. Handles Login
    on<LoginRequested>((event, emit) async {
      emit(AuthLoading()); // Triggers the loading spinner in UI
      final result = await authRepository.login(event.email, event.password);
      result.fold(
        (failure) => emit(AuthError(failure.message)),
        (user) =>
            emit(Authenticated(user)), // Triggers the listener to navigate
      );
    });

    // 3. Handles Registration
    on<RegisterRequested>((event, emit) async {
      emit(AuthLoading());
      final result = await authRepository.register(event.email, event.password);
      result.fold(
        (failure) => emit(AuthError(failure.message)),
        (user) =>
            emit(Authenticated(user)), // Triggers the listener to navigate
      );
    });

    // 4. Handles Logout
    on<LogoutRequested>((event, emit) async {
      emit(AuthLoading());
      await authRepository.logout();
      emit(Unauthenticated());
    });
  }
}
