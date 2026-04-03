import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/get_users.dart';

// EVENTS
abstract class UserEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchUsersEvent extends UserEvent {
  final bool isRefresh;
  FetchUsersEvent({this.isRefresh = false});
}

class LoadMoreUsersEvent extends UserEvent {}

// STATES
abstract class UserState extends Equatable {
  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {}

class UserLoading extends UserState {
  final List<UserEntity> oldUsers;
  final bool isFirstFetch;

  UserLoading(this.oldUsers, {this.isFirstFetch = false});
}

class UserLoaded extends UserState {
  final List<UserEntity> users;
  final bool hasReachedMax;

  UserLoaded({required this.users, required this.hasReachedMax});

  @override
  List<Object?> get props => [users, hasReachedMax];
}

class UserError extends UserState {
  final String message;
  UserError(this.message);
}

// BLOC
class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUsersUseCase getUsersUseCase;

  int currentPage = 1;
  bool hasReachedMax = false;

  UserBloc({required this.getUsersUseCase}) : super(UserInitial()) {
    on<FetchUsersEvent>(_onFetchUsers);
    on<LoadMoreUsersEvent>(_onLoadMoreUsers);
  }

  Future<void> _onFetchUsers(
      FetchUsersEvent event, Emitter<UserState> emit) async {
    if (event.isRefresh) {
      currentPage = 1;
      hasReachedMax = false;
    }

    emit(UserLoading([], isFirstFetch: true));

    final result = await getUsersUseCase.execute(currentPage);

    result.fold(
          (failure) => emit(UserError(failure.message)),
          (users) {
        currentPage++;

        // 🔥 FIX: Reqres returns 6 users per page
        hasReachedMax = users.length < 6;

        emit(UserLoaded(
          users: users,
          hasReachedMax: hasReachedMax,
        ));
      },
    );
  }

  Future<void> _onLoadMoreUsers(
      LoadMoreUsersEvent event, Emitter<UserState> emit) async {
    if (state is UserLoaded && !hasReachedMax) {
      final oldUsers = (state as UserLoaded).users;

      emit(UserLoading(oldUsers));

      final result = await getUsersUseCase.execute(currentPage);

      result.fold(
            (failure) => emit(UserError(failure.message)),
            (users) {
          if (users.isEmpty) {
            hasReachedMax = true;
            emit(UserLoaded(users: oldUsers, hasReachedMax: true));
          } else {
            currentPage++;

            hasReachedMax = users.length < 6;

            emit(UserLoaded(
              users: oldUsers + users,
              hasReachedMax: hasReachedMax,
            ));
          }
        },
      );
    }
  }
}