import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class PawSpinner extends StatefulWidget {
  const PawSpinner({super.key});

  @override
  State<PawSpinner> createState() => _PawSpinnerState();
}

class _PawSpinnerState extends State<PawSpinner>
    with TickerProviderStateMixin {
  late final AnimationController _outerController;
  late final AnimationController _innerController;

  @override
  void initState() {
    super.initState();
    _outerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
    _innerController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _outerController.dispose();
    _innerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring (clockwise)
          RotationTransition(
            turns: _outerController,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accentGold.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accentGold,
                  ),
                ),
              ),
            ),
          ),
          // Inner ring (counter-clockwise)
          RotationTransition(
            turns: Tween(begin: 1.0, end: 0.0).animate(_innerController),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accentGoldLight.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accentGoldLight,
                  ),
                ),
              ),
            ),
          ),
          // Paw emoji
          const Text('🐾', style: TextStyle(fontSize: 24)),
        ],
      ),
    );
  }
}
