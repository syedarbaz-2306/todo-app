import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/repositories/task_repository.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository taskRepository;
  final FirebaseAuth firebaseAuth;

  TaskBloc({required this.taskRepository, required this.firebaseAuth})
    : super(TaskInitial()) {
    on<LoadTasks>((event, emit) async {
      emit(TaskLoading());
      final userId = firebaseAuth.currentUser?.uid;
      if (userId == null) {
        emit(const TaskError('User not authenticated'));
        return;
      }

      final result = await taskRepository.getTasks(userId);
      result.fold(
        (failure) => emit(TaskError(failure.message)),
        (tasks) => emit(TasksLoaded(tasks)),
      );
    });

    on<AddTask>((event, emit) async {
      final userId = firebaseAuth.currentUser?.uid;
      if (userId == null) return;

      final result = await taskRepository.addTask(userId, event.title);
      result.fold(
        (failure) => emit(TaskError(failure.message)),
        (_) => add(LoadTasks()), // Reload tasks after adding
      );
    });

    on<UpdateTask>((event, emit) async {
      final userId = firebaseAuth.currentUser?.uid;
      if (userId == null) return;

      final result = await taskRepository.updateTask(userId, event.task);
      result.fold(
        (failure) => emit(TaskError(failure.message)),
        (_) => add(LoadTasks()), // Reload tasks after updating
      );
    });

    on<DeleteTask>((event, emit) async {
      final userId = firebaseAuth.currentUser?.uid;
      if (userId == null) return;

      final result = await taskRepository.deleteTask(userId, event.taskId);
      result.fold(
        (failure) => emit(TaskError(failure.message)),
        (_) => add(LoadTasks()), // Reload tasks after deleting
      );
    });
  }
}
