import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../providers/providers.dart';

class ModelSetupScreen extends ConsumerStatefulWidget {
  const ModelSetupScreen({super.key});

  @override
  ConsumerState<ModelSetupScreen> createState() => _ModelSetupScreenState();
}

class _ModelSetupScreenState extends ConsumerState<ModelSetupScreen> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(modelSetupProvider, (prev, next) {
      if (next.state == ModelSetupState.ready) {
        Navigator.of(context).pushReplacementNamed(AppRouter.camera);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final setup = ref.watch(modelSetupProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              // Logo
              const Text('🐾', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text(
                'NekoWatch',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'AI 猫行動解析システム',
                style: AppTheme.monoStyle.copyWith(
                  fontSize: 14,
                  color: AppColors.accentGold,
                ),
              ),
              const SizedBox(height: 48),

              // Model Info Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.smart_toy,
                              color: AppColors.accentGold, size: 24),
                          const SizedBox(width: 12),
                          Text(
                            'Gemma 4 E2B',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _infoRow('モデルサイズ', '約 1.5 GB'),
                      _infoRow('必要ストレージ', '3 GB 以上'),
                      _infoRow('動作', '完全オフライン'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Wi-Fi Warning (always show for demo)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.accentGold.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.wifi, color: AppColors.accentGold, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Wi-Fi接続でのダウンロードを推奨します',
                        style: AppTheme.monoStyle.copyWith(
                          color: AppColors.accentGold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Download button / progress
              if (setup.state == ModelSetupState.idle) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        ref.read(modelSetupProvider.notifier).download(),
                    icon: const Icon(Icons.download),
                    label: const Text('ダウンロード開始'),
                  ),
                ),
              ] else if (setup.state == ModelSetupState.downloading) ...[
                Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: setup.progress,
                        minHeight: 8,
                        backgroundColor: AppColors.surfaceDark,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.accentGold),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '受信中... ${(setup.progress * 1500).toInt()} MB / 1.5 GB',
                      style: AppTheme.monoStyle,
                    ),
                  ],
                ),
              ] else if (setup.state == ModelSetupState.initializing) ...[
                const Column(
                  children: [
                    CircularProgressIndicator(color: AppColors.accentGold),
                    SizedBox(height: 12),
                    Text('モデルを初期化中...', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ] else if (setup.state == ModelSetupState.error) ...[
                Card(
                  color: AppColors.errorRed.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppColors.errorRed, size: 32),
                        const SizedBox(height: 8),
                        Text(
                          setup.errorMessage ?? 'ダウンロードに失敗しました',
                          style: const TextStyle(color: AppColors.errorRed),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () =>
                              ref.read(modelSetupProvider.notifier).download(),
                          child: const Text('再試行'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const Spacer(flex: 3),

              // Debug skip button
              if (kDebugMode)
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .pushReplacementNamed(AppRouter.camera),
                  child: Text(
                    'スキップ（デバッグ）',
                    style: AppTheme.monoStyle.copyWith(fontSize: 12),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTheme.monoStyle),
          Text(value,
              style: AppTheme.monoStyle.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}
