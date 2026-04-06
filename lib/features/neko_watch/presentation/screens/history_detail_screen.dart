import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/providers.dart';

class HistoryDetailScreen extends ConsumerWidget {
  const HistoryDetailScreen({super.key, required this.historyId});

  final int historyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(historyDetailProvider(historyId));

    return detailAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accentGold),
        ),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('エラー: $error')),
      ),
      data: (item) {
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('データが見つかりません')),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.backgroundDark,
          appBar: AppBar(
            title: Text(
              _formatDateTime(item.createdAt),
              style: AppTheme.monoStyle.copyWith(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => _deleteAndPop(context, ref),
                icon:
                    const Icon(Icons.delete_outline, color: AppColors.errorRed),
                tooltip: '削除',
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: ClipRRect(
                    child: Image.file(
                      File(item.imagePath),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surfaceDark,
                        child: const Center(
                          child: Icon(Icons.broken_image,
                              color: Colors.white30, size: 48),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Behavior chip
                      Chip(
                        label: Text(item.result.behavior),
                        backgroundColor:
                            AppColors.accentGold.withOpacity(0.15),
                        labelStyle: const TextStyle(
                          color: AppColors.accentGold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Description (no typewriter, selectable)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: SelectableText(
                            item.result.description,
                            style: AppTheme.descriptionStyle,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Mood tags
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: item.result.mood
                            .map((tag) => Chip(label: Text(tag)))
                            .toList(),
                      ),
                      const SizedBox(height: 32),

                      // Share button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _share(
                            item.result.description,
                            item.imagePath,
                          ),
                          icon: const Icon(Icons.ios_share),
                          label: const Text('シェア'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _deleteAndPop(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('削除確認'),
        content: const Text('この解析履歴を削除しますか？'),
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
      await ref.read(getHistoryUseCaseProvider).delete(historyId);
      ref.invalidate(historyProvider);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _share(String text, String imagePath) async {
    await Share.shareXFiles(
      [XFile(imagePath)],
      text: text,
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}/${dt.month.toString().padLeft(2, '0')}/'
        '${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }
}
