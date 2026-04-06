import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class AnalysisStepList extends StatefulWidget {
  const AnalysisStepList({super.key, this.onAllComplete});

  final VoidCallback? onAllComplete;

  @override
  State<AnalysisStepList> createState() => _AnalysisStepListState();
}

class _AnalysisStepListState extends State<AnalysisStepList> {
  static const _steps = [
    '画像を受信しました',
    '猫を検出しています',
    '姿勢・視線を解析中',
    '感情パターンを照合中',
    '解説テキストを生成中',
  ];

  int _visibleCount = 0;
  int _completeCount = 0;
  Timer? _showTimer;
  Timer? _completeTimer;

  @override
  void initState() {
    super.initState();
    _showTimer = Timer.periodic(const Duration(milliseconds: 600), (timer) {
      if (_visibleCount < _steps.length) {
        setState(() => _visibleCount++);
        // Complete previous step
        if (_visibleCount > 1) {
          setState(() => _completeCount = _visibleCount - 1);
        }
      } else {
        timer.cancel();
        // Complete last step after a brief delay
        _completeTimer = Timer(const Duration(milliseconds: 400), () {
          if (mounted) {
            setState(() => _completeCount = _steps.length);
            widget.onAllComplete?.call();
          }
        });
      }
    });
    // Show first step immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visibleCount = 1);
    });
  }

  @override
  void dispose() {
    _showTimer?.cancel();
    _completeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_steps.length, (index) {
        final isVisible = index < _visibleCount;
        final isComplete = index < _completeCount;
        final isCurrent = index == _visibleCount - 1 && !isComplete;

        return AnimatedOpacity(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          opacity: isVisible ? 1.0 : 0.0,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            offset: isVisible ? Offset.zero : const Offset(0, 0.3),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isComplete)
                    const Text(
                      '✅ ',
                      style: TextStyle(fontSize: 14),
                    )
                  else if (isCurrent)
                    const Text(
                      '⏳ ',
                      style: TextStyle(fontSize: 14),
                    )
                  else
                    Text(
                      '・',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.4),
                      ),
                    ),
                  Text(
                    _steps[index],
                    style: AppTheme.monoStyle.copyWith(
                      color: isComplete
                          ? AppColors.successGreen
                          : isCurrent
                              ? Colors.white
                              : Colors.white.withOpacity(0.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
