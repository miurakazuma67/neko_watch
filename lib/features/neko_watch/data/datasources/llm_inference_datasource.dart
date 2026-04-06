import 'dart:math';
import 'dart:typed_data';
import '../../domain/entities/analysis_result.dart';

/// オンデバイスLLM推論データソース
///
/// 実際のプロダクションでは MediaPipe LLM Inference / Google AI Edge SDK を使用。
/// 現在はモックで動作確認用のレスポンスを返す。
class LlmInferenceDatasource {
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    // 実際: モデルファイルのロード・セッション初期化
    await Future.delayed(const Duration(seconds: 2));
    _isInitialized = true;
  }

  Future<void> dispose() async {
    _isInitialized = false;
  }

  Future<AnalysisResult> analyze(Uint8List imageBytes) async {
    if (!_isInitialized) {
      throw StateError('LLM is not initialized. Call initialize() first.');
    }

    // 実際の実装では:
    // 1. imageBytes を前処理（リサイズ・正規化）
    // 2. プロンプトと共にモデルに投入
    // 3. JSONレスポンスをパース
    await Future.delayed(const Duration(seconds: 3));

    return _generateMockResult();
  }

  AnalysisResult _generateMockResult() {
    final random = Random();
    final scenarios = [
      const AnalysisResult(
        description: 'ふわふわのベッドの中で丸くなっています。目を細めており、とても満足そうな様子です。しっぽがゆったりと揺れていて、深いリラックス状態にあることが伺えます。',
        mood: ['くつろぎ中', 'まどろみ', '安心'],
        behavior: 'くつろぎ中',
        confidence: 0.95,
      ),
      const AnalysisResult(
        description: '窓の外をじっと見つめています。耳がピンと立ち、ひげが前方に向いていることから、外の何かに強い関心を示しています。狩猟本能が刺激されているようです。',
        mood: ['集中', '警戒', '興奮'],
        behavior: '外敵確認中',
        confidence: 0.88,
      ),
      const AnalysisResult(
        description: '前足を器用に使って毛づくろいをしています。丁寧に体を舐めている様子から、落ち着いた状態であることがわかります。清潔好きな一面が見られます。',
        mood: ['リラックス', '清潔', '平穏'],
        behavior: '毛づくろい中',
        confidence: 0.92,
      ),
      const AnalysisResult(
        description: 'お気に入りのおもちゃに向かって低い姿勢を取っています。おしりを左右に振りながら、飛びかかるタイミングを計っているようです。遊びモード全開です。',
        mood: ['遊び', '興奮', '集中'],
        behavior: '狩りごっこ中',
        confidence: 0.90,
      ),
      const AnalysisResult(
        description: 'キッチンの方を見ながら大きな声で鳴いています。しっぽをピンと立てて飼い主のそばに近づいており、ごはんの催促をしているようです。',
        mood: ['空腹', '期待', 'おねだり'],
        behavior: 'ごはん催促中',
        confidence: 0.87,
      ),
    ];

    return scenarios[random.nextInt(scenarios.length)];
  }
}
