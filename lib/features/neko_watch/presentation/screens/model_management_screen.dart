import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../providers/providers.dart';

class ModelManagementScreen extends ConsumerWidget {
  const ModelManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final llm = ref.watch(llmDatasourceProvider);
    final isInstalled = llm.isInitialized;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('モデル管理'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Model status card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isInstalled ? Icons.check_circle : Icons.cancel,
                          color: isInstalled
                              ? AppColors.successGreen
                              : AppColors.errorRed,
                          size: 24,
                        ),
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
                    const SizedBox(height: 16),
                    _infoRow('状態', isInstalled ? 'Ready' : 'Not Installed'),
                    _infoRow('バージョン', '4.0-e2b-q4'),
                    _infoRow('ファイルサイズ', '約 1.5 GB'),
                    const SizedBox(height: 16),

                    // Storage usage
                    Text('ストレージ使用状況', style: AppTheme.monoStyle),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: isInstalled ? 0.35 : 0.05,
                        minHeight: 8,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isInstalled
                              ? AppColors.accentGold
                              : Colors.white24,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isInstalled ? '1.5 GB / 4.2 GB 使用中' : '0.1 GB / 4.2 GB 使用中',
                      style: AppTheme.monoStyle.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons
            if (isInstalled)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmDelete(context, ref),
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.errorRed),
                  label: const Text('モデルを削除'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.errorRed,
                    side: const BorderSide(color: AppColors.errorRed),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context)
                      .pushReplacementNamed(AppRouter.modelSetup),
                  icon: const Icon(Icons.download),
                  label: const Text('モデルをダウンロード'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('モデル削除'),
        content: const Text(
          'モデルを削除すると、再ダウンロードが必要になります。削除しますか？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.errorRed),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(llmDatasourceProvider).dispose();
      if (context.mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRouter.modelSetup, (_) => false);
      }
    }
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
