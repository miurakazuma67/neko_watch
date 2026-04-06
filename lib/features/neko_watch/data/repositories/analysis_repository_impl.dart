import 'dart:typed_data';
import '../../domain/entities/analysis_result.dart';
import '../../domain/entities/analysis_history_item.dart';
import '../../domain/repositories/analysis_repository.dart';
import '../datasources/llm_inference_datasource.dart';
import '../datasources/analysis_local_datasource.dart';

class AnalysisRepositoryImpl implements AnalysisRepository {
  final LlmInferenceDatasource _llmDatasource;
  final AnalysisLocalDatasource _localDatasource;

  AnalysisRepositoryImpl(this._llmDatasource, this._localDatasource);

  @override
  Future<AnalysisResult> analyzeImage(Uint8List imageBytes) {
    return _llmDatasource.analyze(imageBytes);
  }

  @override
  Future<void> saveResult(String imagePath, AnalysisResult result) {
    return _localDatasource.insert(imagePath, result);
  }

  @override
  Future<List<AnalysisHistoryItem>> getHistory() {
    return _localDatasource.getAll();
  }

  @override
  Future<AnalysisHistoryItem?> getHistoryById(int id) {
    return _localDatasource.getById(id);
  }

  @override
  Future<void> deleteHistory(int id) {
    return _localDatasource.delete(id);
  }
}
