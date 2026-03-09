import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/task_entity.dart';

abstract class TaskRepository {
  Future<Either<Failure, List<TaskEntity>>> getTasks(String userId);
  Future<Either<Failure, TaskEntity>> addTask(String userId, String title);
  Future<Either<Failure, TaskEntity>> updateTask(
    String userId,
    TaskEntity task,
  );
  Future<Either<Failure, void>> deleteTask(String userId, String taskId);
}

