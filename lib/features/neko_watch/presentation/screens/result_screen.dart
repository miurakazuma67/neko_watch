import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../providers/providers.dart';
import '../widgets/typewriter_text.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  double _moodTagOpacity = 0.0;

  @override
  Widget build(BuildContext context) {
    final analysis = ref.watch(analysisProvider);
    final result = analysis.result;
    final imagePath = analysis.imagePath;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('解析結果')),
        body: const Center(child: Text('結果がありません')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: const Text('解析結果'),
        leading: IconButton(
          onPressed: () => Navigator.of(context)
              .pushNamedAndRemoveUntil(AppRouter.camera, (_) => false),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            onPressed: () => _share(result.description, imagePath),
            icon: const Icon(Icons.ios_share),
            tooltip: '共有',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (imagePath != null)
              AspectRatio(
                aspectRatio: 4 / 3,
                child: ClipRRect(
                  child: Image.file(
                    File(imagePath),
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
                  // Behavior chip + timestamp
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        label: Text(result.behavior),
                        backgroundColor:
                            AppColors.accentGold.withOpacity(0.15),
                        labelStyle: const TextStyle(
                          color: AppColors.accentGold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _formatTime(DateTime.now()),
                        style: AppTheme.monoStyle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Description with typewriter
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: TypewriterText(
                        text: result.description,
                        onComplete: () {
                          setState(() {
                                _moodTagOpacity = 1.0;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Mood tags (fade in after typewriter)
                  AnimatedOpacity(
                    opacity: _moodTagOpacity,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeIn,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: result.mood
                          .map((tag) => Chip(label: Text(tag)))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context)
                              .pushNamedAndRemoveUntil(
                                  AppRouter.camera, (_) => false),
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('再撮影'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white24),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _shareToNekoDiary(
                              result.description, imagePath),
                          icon: const Text('🐱', style: TextStyle(fontSize: 18)),
                          label: const Text('NekoDiaryに投稿'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRouter.history),
                      child: const Text('履歴を見る'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}';
  }

  Future<void> _share(String text, String? imagePath) async {
    if (imagePath != null) {
      await Share.shareXFiles(
        [XFile(imagePath)],
        text: text,
      );
    } else {
      await Share.share(text);
    }
  }

  void _shareToNekoDiary(String text, String? imagePath) {
    // Deep link to NekoDiary app
    // Fallback: share with share sheet
    _share(text, imagePath);
  }
}
