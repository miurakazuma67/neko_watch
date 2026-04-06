import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../../data/datasources/analysis_local_datasource.dart';
import '../../data/datasources/llm_inference_datasource.dart';
import '../../data/repositories/analysis_repository_impl.dart';
import '../../domain/entities/analysis_result.dart';
import '../../domain/entities/analysis_history_item.dart';
import '../../domain/repositories/analysis_repository.dart';
import '../../domain/usecases/analyze_cat_usecase.dart';
import '../../domain/usecases/get_history_usecase.dart';

// --- Datasources ---
final llmDatasourceProvider = Provider<LlmInferenceDatasource>((ref) {
  return LlmInferenceDatasource();
});

final localDatasourceProvider = Provider<AnalysisLocalDatasource>((ref) {
  return AnalysisLocalDatasource();
});

// --- Repository ---
final analysisRepositoryProvider = Provider<AnalysisRepository>((ref) {
  return AnalysisRepositoryImpl(
    ref.watch(llmDatasourceProvider),
    ref.watch(localDatasourceProvider),
  );
});

// --- UseCases ---
final analyzeCatUseCaseProvider = Provider<AnalyzeCatUseCase>((ref) {
  return AnalyzeCatUseCase(ref.watch(analysisRepositoryProvider));
});

final getHistoryUseCaseProvider = Provider<GetHistoryUseCase>((ref) {
  return GetHistoryUseCase(ref.watch(analysisRepositoryProvider));
});

// --- Model Setup ---
enum ModelSetupState { idle, downloading, initializing, ready, error }

class ModelSetupInfo {
  final ModelSetupState state;
  final double progress;
  final String? errorMessage;

  const ModelSetupInfo({
    required this.state,
    this.progress = 0.0,
    this.errorMessage,
  });
}

class ModelSetupNotifier extends StateNotifier<ModelSetupInfo> {
  final LlmInferenceDatasource _llm;

  ModelSetupNotifier(this._llm)
      : super(const ModelSetupInfo(state: ModelSetupState.idle));

  Future<void> download() async {
    state = const ModelSetupInfo(state: ModelSetupState.downloading);
    try {
      // Simulate download progress
      for (var i = 0; i <= 100; i += 2) {
        await Future.delayed(const Duration(milliseconds: 50));
        state = ModelSetupInfo(
          state: ModelSetupState.downloading,
          progress: i / 100,
        );
      }
      state = const ModelSetupInfo(state: ModelSetupState.initializing);
      await _llm.initialize();
      state = const ModelSetupInfo(state: ModelSetupState.ready);
    } catch (e) {
      state = ModelSetupInfo(
        state: ModelSetupState.error,
        errorMessage: e.toString(),
      );
    }
  }
}

final modelSetupProvider =
    StateNotifierProvider<ModelSetupNotifier, ModelSetupInfo>((ref) {
  return ModelSetupNotifier(ref.watch(llmDatasourceProvider));
});

// --- Analysis ---
class AnalysisInfo {
  final bool isAnalyzing;
  final AnalysisResult? result;
  final String? imagePath;
  final String? errorMessage;

  const AnalysisInfo({
    this.isAnalyzing = false,
    this.result,
    this.imagePath,
    this.errorMessage,
  });
}

class AnalysisNotifier extends StateNotifier<AnalysisInfo> {
  final AnalyzeCatUseCase _useCase;

  AnalysisNotifier(this._useCase) : super(const AnalysisInfo());

  Future<void> analyze(Uint8List imageBytes, String imagePath) async {
    state = AnalysisInfo(isAnalyzing: true, imagePath: imagePath);
    try {
      final result = await _useCase.call(imageBytes, imagePath);
      state = AnalysisInfo(result: result, imagePath: imagePath);
    } catch (e) {
      state = AnalysisInfo(errorMessage: e.toString());
    }
  }

  void reset() {
    state = const AnalysisInfo();
  }
}

final analysisProvider =
    StateNotifierProvider<AnalysisNotifier, AnalysisInfo>((ref) {
  return AnalysisNotifier(ref.watch(analyzeCatUseCaseProvider));
});

// --- History ---
final historyProvider =
    FutureProvider<List<AnalysisHistoryItem>>((ref) async {
  return ref.watch(getHistoryUseCaseProvider).call();
});

final historyDetailProvider =
    FutureProvider.family<AnalysisHistoryItem?, int>((ref, id) async {
  return ref.watch(getHistoryUseCaseProvider).getById(id);
});

// --- Typewriter complete flag ---
final typewriterCompleteProvider = StateProvider<bool>((ref) => false);

// --- Image save helper ---
Future<String> saveImageToLocal(Uint8List bytes) async {
  final dir = await getApplicationDocumentsDirectory();
  final fileName = '${const Uuid().v4()}.jpg';
  final filePath = p.join(dir.path, 'neko_watch_images', fileName);
  final file = File(filePath);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes);
  return filePath;
}
