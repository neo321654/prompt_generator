import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';

abstract class PromptRepository {
  Future<Either<Failure, String>> generate(String prompt);
}
