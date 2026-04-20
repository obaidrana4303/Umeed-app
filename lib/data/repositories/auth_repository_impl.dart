import 'package:dartz/dartz.dart';
import 'package:umeed_app/core/errors/failures.dart';
import 'package:umeed_app/data/services/firebase_auth_service.dart';
import 'package:umeed_app/data/models/user_model.dart';

class AuthRepositoryImpl {
  final FirebaseAuthService _authService;

  AuthRepositoryImpl(this._authService);

  Future<Either<Failure, UserModel>> login(
      String email, String password) async {
    try {
      final user = await _authService.login(email, password);
      return Right(user);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, UserModel>> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? organizationName,
  }) async {
    try {
      final user = await _authService.register(
        name: name,
        email: email,
        password: password,
        role: role,
        organizationName: organizationName,
      );
      return Right(user);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, UserModel>> signInWithGoogle() async {
    try {
      final user = await _authService.signInWithGoogle();
      return Right(user);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<void> logout() async {
    await _authService.logout();
  }

  Future<Either<Failure, UserModel>> getCurrentUser() async {
    try {
      final user = await _authService.getCurrentUser();
      return Right(user);
    } on Failure catch (e) {
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
