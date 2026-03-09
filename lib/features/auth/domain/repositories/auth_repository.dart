import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthUser>> login(String email, String password);
  Future<Either<Failure, AuthUser>> register(String email, String password);
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, AuthUser?>> getCurrentUser();
}
