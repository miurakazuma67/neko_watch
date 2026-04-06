import 'analysis_result.dart';

class AnalysisHistoryItem {
  final int id;
  final String imagePath;
  final AnalysisResult result;
  final DateTime createdAt;

  const AnalysisHistoryItem({
    required this.id,
    required this.imagePath,
    required this.result,
    required this.createdAt,
  });
}
