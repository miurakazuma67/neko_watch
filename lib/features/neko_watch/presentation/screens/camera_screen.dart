import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../providers/providers.dart';
import '../widgets/grid_overlay.dart';
import '../widgets/corner_brackets.dart';
import 'analysis_overlay_screen.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  int _currentCameraIndex = 0;
  bool _isInitialized = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        setState(() => _errorMessage = 'カメラが見つかりません');
        return;
      }
      await _setupCamera(_cameras![_currentCameraIndex]);
    } catch (e) {
      setState(() => _errorMessage = 'カメラの初期化に失敗: $e');
    }
  }

  Future<void> _setupCamera(CameraDescription camera) async {
    _controller?.dispose();
    _controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (mounted) setState(() => _isInitialized = true);
    } catch (e) {
      setState(() => _errorMessage = 'カメラの起動に失敗: $e');
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;
    setState(() => _isInitialized = false);
    _currentCameraIndex = (_currentCameraIndex + 1) % _cameras!.length;
    await _setupCamera(_cameras![_currentCameraIndex]);
  }

  Future<void> _capture() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    try {
      final xFile = await _controller!.takePicture();
      final bytes = await xFile.readAsBytes();
      await _startAnalysis(bytes);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('撮影に失敗しました: $e')),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: ImageSource.gallery);
    if (xFile == null) return;
    final bytes = await xFile.readAsBytes();
    await _startAnalysis(bytes);
  }

  Future<void> _startAnalysis(Uint8List bytes) async {
    final imagePath = await saveImageToLocal(bytes);
    if (!mounted) return;

    // Show analysis overlay
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      pageBuilder: (context, _, __) {
        return AnalysisOverlayScreen(
          imageBytes: bytes,
          imagePath: imagePath,
        );
      },
    );

    // Start analysis
    ref.read(analysisProvider.notifier).analyze(bytes, imagePath);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('NekoWatch'),
            const SizedBox(width: 6),
            const Text('🐾', style: TextStyle(fontSize: 20)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRouter.history),
            icon: const Icon(Icons.history),
            tooltip: '履歴',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'model') {
                Navigator.of(context).pushNamed(AppRouter.modelManagement);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'model',
                child: Row(
                  children: [
                    Icon(Icons.smart_toy, size: 20),
                    SizedBox(width: 8),
                    Text('モデル管理'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Camera preview area
          Expanded(
            child: _buildCameraPreview(),
          ),
          // Bottom controls
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
            color: AppColors.surfaceDark,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Gallery button
                _buildControlButton(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: _pickFromGallery,
                ),
                // Capture button
                GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Flip camera button
                _buildControlButton(
                  icon: Icons.flip_camera_ios,
                  label: 'Flip',
                  onTap: _flipCamera,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_errorMessage != null) {
      return _buildPlaceholder(_errorMessage!);
    }
    if (!_isInitialized || _controller == null) {
      return _buildPlaceholder('カメラを準備中...');
    }

    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Camera preview
          AspectRatio(
            aspectRatio: 3 / 4,
            child: CameraPreview(_controller!),
          ),
          // Grid overlay
          const GridOverlay(),
          // Corner brackets
          const CornerBrackets(),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(String message) {
    return Container(
      color: AppColors.backgroundDark,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.camera_alt, size: 64, color: Colors.white.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(
              message,
              style: AppTheme.monoStyle.copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 28),
          const SizedBox(height: 4),
          Text(label, style: AppTheme.monoStyle.copyWith(fontSize: 10)),
        ],
      ),
    );
  }
}
