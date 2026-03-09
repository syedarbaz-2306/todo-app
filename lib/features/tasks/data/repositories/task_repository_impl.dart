import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasource/task_remote_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remoteDataSource;
  final FirebaseAuth firebaseAuth;

  TaskRepositoryImpl({
    required this.remoteDataSource,
    required this.firebaseAuth,
  });

  Future<String> _getToken() async {
    final user = firebaseAuth.currentUser;
    if (user == null) throw Exception('User not logged in');
    return await user.getIdToken() ?? '';
  }

  @override
  Future<Either<Failure, List<TaskEntity>>> getTasks(String userId) async {
    try {
      final token = await _getToken();
      final tasks = await remoteDataSource.getTasks(userId, token);
      return Right(tasks);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> addTask(
    String userId,
    String title,
  ) async {
    try {
      final token = await _getToken();
      final task = await remoteDataSource.addTask(userId, token, title);
      return Right(task);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> updateTask(
    String userId,
    TaskEntity task,
  ) async {
    try {
      final token = await _getToken();
      final taskModel = TaskModel(
        id: task.id,
        title: task.title,
        isCompleted: task.isCompleted,
      );
      final updatedTask = await remoteDataSource.updateTask(
        userId,
        token,
        taskModel,
      );
      return Right(updatedTask);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(String userId, String taskId) async {
    try {
      final token = await _getToken();
      await remoteDataSource.deleteTask(userId, token, taskId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
