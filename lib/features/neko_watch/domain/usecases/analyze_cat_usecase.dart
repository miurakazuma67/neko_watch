import 'dart:typed_data';
import '../entities/analysis_result.dart';
import '../repositories/analysis_repository.dart';

class AnalyzeCatUseCase {
  final AnalysisRepository _repository;

  AnalyzeCatUseCase(this._repository);

  Future<AnalysisResult> call(Uint8List imageBytes, String imagePath) async {
    final result = await _repository.analyzeImage(imageBytes);
    await _repository.saveResult(imagePath, result);
    return result;
  }
}
