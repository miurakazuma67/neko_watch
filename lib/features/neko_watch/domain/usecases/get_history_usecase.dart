import '../entities/analysis_history_item.dart';
import '../repositories/analysis_repository.dart';

class GetHistoryUseCase {
  final AnalysisRepository _repository;

  GetHistoryUseCase(this._repository);

  Future<List<AnalysisHistoryItem>> call() => _repository.getHistory();

  Future<AnalysisHistoryItem?> getById(int id) => _repository.getHistoryById(id);

  Future<void> delete(int id) => _repository.deleteHistory(id);
}
