import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/player.dart';
import '../../domain/usecases/auth_usecases.dart';

// ─── EVENTS ────────────────────────────────────────────────────

abstract class AuthEvent extends Equatable {
  @override List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String username;
  AuthLoginRequested(this.username);
  @override List<Object?> get props => [username];
}

class AuthLogoutRequested extends AuthEvent {}

// ─── STATE ─────────────────────────────────────────────────────

abstract class AuthState extends Equatable {
  @override List<Object?> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final Player player;
  AuthAuthenticated(this.player);
  @override List<Object?> get props => [player];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
  @override List<Object?> get props => [message];
}

// ─── BLOC ──────────────────────────────────────────────────────

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginOrRegisterUseCase _loginOrRegister;
  final LoadCurrentPlayerUseCase _loadCurrent;
  final LogoutUseCase _logout;

  AuthBloc({
    required LoginOrRegisterUseCase loginOrRegister,
    required LoadCurrentPlayerUseCase loadCurrent,
    required LogoutUseCase logout,
  })  : _loginOrRegister = loginOrRegister,
        _loadCurrent = loadCurrent,
        _logout = logout,
        super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthLoginRequested>(_onLogin);
    on<AuthLogoutRequested>(_onLogout);
  }

  Future<void> _onCheck(AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final player = await _loadCurrent.execute();
      if (player != null) {
        emit(AuthAuthenticated(player));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final username = event.username.trim();
      if (username.length < 2 || username.length > 20) {
        emit(AuthError('Le pseudo doit contenir entre 2 et 20 caractères'));
        return;
      }
      final player = await _loginOrRegister.execute(username);
      emit(AuthAuthenticated(player));
    } on Exception catch (e) {
      emit(AuthError('Erreur de connexion. Vérifie ta connexion internet.'));
    }
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _logout.execute();
    emit(AuthUnauthenticated());
  }
}
