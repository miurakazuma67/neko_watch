import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ScanBeam extends StatefulWidget {
  const ScanBeam({super.key});

  @override
  State<ScanBeam> createState() => _ScanBeamState();
}

class _ScanBeamState extends State<ScanBeam>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final yPosition = Curves.easeInOut.transform(_controller.value) *
                (constraints.maxHeight - 4);
            return Stack(
              children: [
                Positioned(
                  top: yPosition,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentGold.withOpacity(0.6),
                          blurRadius: 12,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Container(
                      color: AppColors.accentGold.withOpacity(0.8),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
