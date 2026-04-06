import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../providers/providers.dart';
import '../widgets/scan_beam.dart';
import '../widgets/corner_brackets.dart';
import '../widgets/particle_field.dart';
import '../widgets/paw_spinner.dart';
import '../widgets/step_list.dart';

class AnalysisOverlayScreen extends ConsumerStatefulWidget {
  const AnalysisOverlayScreen({
    super.key,
    required this.imageBytes,
    required this.imagePath,
  });

  final Uint8List imageBytes;
  final String imagePath;

  @override
  ConsumerState<AnalysisOverlayScreen> createState() =>
      _AnalysisOverlayScreenState();
}

class _AnalysisOverlayScreenState extends ConsumerState<AnalysisOverlayScreen> {
  bool _stepsComplete = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(analysisProvider, (prev, next) {
      if (next.result != null && _stepsComplete) {
        _navigateToResult();
      }
      if (next.errorMessage != null) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('解析に失敗しました: ${next.errorMessage}'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    });
  }

  void _navigateToResult() {
    Future.delayed(const Duration(milliseconds: 750), () {
      if (!mounted) return;
      Navigator.of(context).pop(); // Close overlay
      Navigator.of(context).pushNamed(AppRouter.result);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(analysisProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Image.memory(
            widget.imageBytes,
            fit: BoxFit.cover,
          ),

          // Dim overlay with blur
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
            child: Container(
              color: const Color.fromRGBO(0, 0, 0, 0.72),
            ),
          ),

          // Scan beam
          const ScanBeam(),

          // Animated corner brackets
          const AnimatedCornerBrackets(),

          // Particle field
          const ParticleField(),

          // Center content
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),

                // Paw spinner
                const PawSpinner(),
                const SizedBox(height: 20),

                // HUD label
                Text(
                  '解析中…',
                  style: AppTheme.hudStyle,
                ),
                const SizedBox(height: 32),

                // Step list
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: AnalysisStepList(
                    onAllComplete: () {
                      setState(() => _stepsComplete = true);
                      // If analysis already done, navigate
                      final current = ref.read(analysisProvider);
                      if (current.result != null) {
                        _navigateToResult();
                      }
                    },
                  ),
                ),

                const Spacer(flex: 4),
              ],
            ),
          ),

          // Bottom progress bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: _stepsComplete ? 1.0 : 0.85),
              duration: Duration(milliseconds: _stepsComplete ? 500 : 3000),
              curve: Curves.easeInOut,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 4,
                  backgroundColor: AppColors.surfaceDark,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.accentGold),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
