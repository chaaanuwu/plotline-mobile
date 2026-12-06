import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/history/domain/repository/history_repository.dart';

class AddWatchedMovieUsecase implements UseCase<Either<String, Unit>, String> {
  final HistoryRepository repository;

  AddWatchedMovieUsecase({required this.repository});

  @override
  Future<Either<String, Unit>> call(String params) {
    return repository.addMovieToHistory(params);
  }
}
