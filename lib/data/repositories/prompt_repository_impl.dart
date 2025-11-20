import 'package:dartz/dartz.dart';

import '../../core/error/failures.dart';
import '../../domain/repositories/prompt_repository.dart';
import '../datasources/prompt_remote_data_source.dart';

class PromptRepositoryImpl implements PromptRepository {
  final PromptRemoteDataSource remoteDataSource;

  PromptRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, String>> generate(String prompt) async {
    try {
      final imageUrl = await remoteDataSource.generate(prompt);
      return Right(imageUrl);
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString().replaceAll('Exception: ', '')));
    }
  }
}
