import 'dart:typed_data';
import '../entities/analysis_result.dart';
import '../entities/analysis_history_item.dart';

abstract class AnalysisRepository {
  Future<AnalysisResult> analyzeImage(Uint8List imageBytes);
  Future<void> saveResult(String imagePath, AnalysisResult result);
  Future<List<AnalysisHistoryItem>> getHistory();
  Future<AnalysisHistoryItem?> getHistoryById(int id);
  Future<void> deleteHistory(int id);
}
